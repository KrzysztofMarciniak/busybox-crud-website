#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/partials/query.sh
. /var/www/localhost/htdocs/cgi-bin/partials/tags_for_article.sh
. /var/www/localhost/htdocs/cgi-bin/partials/pagination.sh

DB="${DB:-/var/www/localhost/db/database.db}"

PAGE=$(get_query_param "page" "$QUERY_STRING")
case "$PAGE" in
    ''|*[!0-9]*) PAGE=1 ;;
esac

PER_PAGE=10

total_articles=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM articles;")
total_pages=$(( (total_articles + PER_PAGE - 1) / PER_PAGE ))
[ "$total_pages" -lt 1 ] && total_pages=1

[ "$PAGE" -gt "$total_pages" ] && PAGE="$total_pages"
[ "$PAGE" -lt 1 ] && PAGE=1

OFFSET=$(( (PAGE - 1) * PER_PAGE ))

articles=$(sqlite3 -noheader -separator '|' "$DB" "
SELECT a.id,
       a.title,
       a.date
FROM articles a
ORDER BY a.date DESC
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

while IFS='|' read -r id title date; do
    [ -z "$id" ] && continue
    i=$((i+1))
    t=$(sanitize "$title")
    d=$(sanitize "$date")
    tags_html=$(render_article_tags "$id")
    if [ "$ADMIN" -eq 1 ]; then
        row="<label class=\"article-row\"><input type=\"checkbox\" name=\"id\" value=\"$id\"> <a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>${tags_html}</label>"
    else
        row="<div class=\"article-row\"><a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>${tags_html}</div>"
    fi
    if [ "$i" -le "$half" ]; then
        col1="${col1}${row}"
    else
        col2="${col2}${row}"
    fi
done <<EOF
$articles
EOF

render_pagination "/articles" "page" "" "$PAGE" "$total_pages" 10

nav="$PAGINATION_HTML"

if [ "$ADMIN" -eq 1 ]; then
ACTIVE="/articles" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<form method="post" action="/delete">
<input type="hidden" name="csrf" value="$CSRF_TOKEN" />
<main class="index-grid" aria-label="Articles">
  <div class="col" aria-label="Left column">$col1</div>
  <div class="col" aria-label="Right column">$col2</div>
</main>
<br><br>
<div class="center-text">
  <button type="submit">Delete selected</button>
</div>
<a href="/add">Add article</a>
<a href="/manage">Manage tags</a>
<br><br>
$nav
</form>
HTML
else

ACTIVE="/articles" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main class="index-grid" aria-label="Articles">
  <div class="col" aria-label="Left column">$col1</div>
  <div class="col" aria-label="Right column">$col2</div>
</main>
<br><br>
$nav
<br><br>
HTML
fi
