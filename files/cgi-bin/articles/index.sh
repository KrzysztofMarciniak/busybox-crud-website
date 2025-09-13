#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
DB="${DB:-/var/www/localhost/db/database.db}"

# fetch all articles ordered by date, no header, pipe-separated
articles=$(sqlite3 -noheader -separator '|' "$DB" "SELECT id, title, date FROM articles ORDER BY date ASC;")

# count and split point (first half gets the extra when odd)
total=$(printf '%s\n' "$articles" | awk 'NF{c++} END{print c+0}')
half=$(( (total + 1) / 2 ))

col1=""
col2=""
i=0
while IFS='|' read -r id title date; do
    [ -z "$id" ] && continue
    i=$((i+1))
    row="<div class=\"article\"><a href=\"/articles/$id.html\">$title</a><span class=\"date\">$date</span></div>"
    if [ "$i" -le "$half" ]; then
        col1="$col1$row"
    else
        col2="$col2$row"
    fi
done <<EOF
$articles
EOF

ACTIVE="/articles" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main class="index-grid">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
</main>
HTML
