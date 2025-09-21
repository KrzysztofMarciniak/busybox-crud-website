#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

DB="${DB:-/var/www/localhost/db/database.db}"

PAGE=$(echo "$QUERY_STRING" | sed -n 's/.*page=\([0-9]*\).*/\1/p')
PAGE=$(sanitize "${PAGE:-1}")
PER_PAGE=10
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

articles=$(sqlite3 -noheader -separator '|' "$DB" "
SELECT a.id,
       a.title,
       a.date,
       IFNULL(GROUP_CONCAT(t.tag, ', '), '')
FROM articles a
LEFT JOIN article_tags at ON a.id=at.article_id
LEFT JOIN tags t ON at.tag_id=t.id
GROUP BY a.id
ORDER BY a.date ASC
LIMIT $PER_PAGE OFFSET $OFFSET;
")

lines=$(printf '%s\n' "$articles" | awk 'NF{c++} END{print c+0}')
half=$(( (lines + 1) / 2 ))

ADMIN=0
if validate_session; then
    ADMIN=1
    CSRF_TOKEN=$(generate_csrf_token)
fi

col1=""
col2=""
i=0
while IFS='|' read -r id title date tags; do
    [ -z "$id" ] && continue
    i=$((i+1))
    t=$(sanitize "$title")
    d=$(sanitize "$date")
    tags_html=""
    if [ -n "$tags" ]; then
        tags_html="<small class=\"tags\">$(echo "$tags" | awk -F', ' '{for (i=1;i<=NF;i++) printf "<a href=\"/tag?search=%s\" class=\"tag\">%s</a>%s", $i, $i, (i<NF?" ":"") }')</small>"
    fi
    if [ "$ADMIN" -eq 1 ]; then
        row="<label class=\"article-row\"><input type=\"checkbox\" name=\"id\" value=\"$id\"> <a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>$tags_html</label>"
    else
        row="<div class=\"article-row\"><a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>$tags_html</div>"
    fi
    if [ "$i" -le "$half" ]; then
        col1="$col1$row"
    else
        col2="$col2$row"
    fi
done <<EOF
$articles
EOF

total_articles=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM articles;")
total_pages=$(( (total_articles + PER_PAGE - 1) / PER_PAGE ))

nav=""
if [ "$PAGE" -gt 1 ]; then
    prev=$((PAGE - 1))
    nav="<a href=\"/articles/index.sh?page=$prev\">&laquo; Previous</a>"
fi
if [ "$PAGE" -lt "$total_pages" ]; then
    next=$((PAGE + 1))
    [ -n "$nav" ] && nav="$nav | "
    nav="$nav<a href=\"/articles/index.sh?page=$next\">Next &raquo;</a>"
fi
[ -n "$nav" ] && nav="<div class=\"pagination\">$nav</div>"

if [ "$ADMIN" -eq 1 ]; then
ACTIVE="/articles" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<form method="post" action="/delete">
<input type="hidden" name="csrf" value="$CSRF_TOKEN" />
<main class="index-grid">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
</main>
<br><br>
<div class="center-text">
  <button type="submit">Delete selected</button>
</div>
<a href="/article/add">Add article</a>
<a href="/tags/manage">Manage tags</a>
<br><br>
$nav
</form>
HTML
else
ACTIVE="/articles" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main class="index-grid">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
</main>
<br><br>
$nav
<br><br>
HTML
fi
