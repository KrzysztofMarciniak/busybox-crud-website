#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
DB="${DB:-/var/www/localhost/db/database.db}"

PAGE=$(echo "$QUERY_STRING" | sed -n 's/.*page=\([0-9]*\).*/\1/p')
PAGE=$(sanitize "${PAGE:-1}")
PER_PAGE=10
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# fetch articles for this page
articles=$(sqlite3 -noheader -separator '|' "$DB" \
"SELECT id, title, date FROM articles ORDER BY date ASC LIMIT $PER_PAGE OFFSET $OFFSET;")

# split point (first half -> col1, second half -> col2)
lines=$(printf '%s\n' "$articles" | awk 'NF{c++} END{print c+0}')
half=$(( (lines + 1) / 2 ))

col1=""
col2=""
i=0
while IFS='|' read -r id title date; do
    [ -z "$id" ] && continue
    i=$((i+1))
    row="<div class=\"article\"><a href=\"/articles/$id.html\">$(sanitize "$title")</a><span class=\"date\">$(sanitize "$date")</span></div>"
    if [ "$i" -le "$half" ]; then
        col1="$col1$row"
    else
        col2="$col2$row"
    fi
done <<EOF
$articles
EOF

# navigation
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

ACTIVE="/articles" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main class="index-grid">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
</main>
<br><br>
$nav
HTML
