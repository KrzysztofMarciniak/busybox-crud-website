#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/redirect.sh
. /var/www/localhost/htdocs/cgi-bin/partials/query.sh
. /var/www/localhost/htdocs/cgi-bin/partials/html_escape.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_encode.sh
. /var/www/localhost/htdocs/cgi-bin/partials/pagination.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=30
SEP=$'\x1F'

PAGE=$(get_query_param "page" "$QUERY_STRING")
case "$PAGE" in ''|*[!0-9]*|0) PAGE=1 ;; esac

OFFSET=$(( (PAGE - 1) * PER_PAGE ))

total_tags=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM tags;")
case "$total_tags" in ''|*[!0-9]*) total_tags=0 ;; esac
total_pages=$(( (total_tags + PER_PAGE - 1) / PER_PAGE ))
[ "$total_pages" -lt 1 ] && total_pages=1
[ "$PAGE" -gt "$total_pages" ] && PAGE="$total_pages"

tags=$(sqlite3 -noheader -separator "$SEP" "$DB" "
SELECT tag FROM tags
ORDER BY tag ASC
LIMIT $PER_PAGE OFFSET $OFFSET;
")

col1=""
col2=""
col3=""
i=0

while IFS= read -r tag || [ -n "$tag" ]; do
    [ -z "$tag" ] && continue
    i=$((i+1))
    t=$(sanitize "$tag")
    t_esc=$(html_escape "$t")
    t_link=$(url_encode "$t")
    row="<a href=\"/tag?search=${t_link}&amp;page=1\">${t_esc}</a><br>"
    if [ "$i" -le 10 ]; then
        col1="${col1}${row}"
    elif [ "$i" -le 20 ]; then
        col2="${col2}${row}"
    else
        col3="${col3}${row}"
    fi
done <<EOF
$tags
EOF

render_pagination "/tags" "" "" "$PAGE" "$total_pages" 7
nav="$PAGINATION_HTML"

ACTIVE="/tags" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<p>Page $PAGE of $total_pages</p>
<main class="index-grid" aria-label="Tag list">
  <div class="col" aria-label="Column 1">$col1</div>
  <div class="col" aria-label="Column 2">$col2</div>
  <div class="col" aria-label="Column 3">$col3</div>
</main>
<br><br>
$nav
<br><br>
HTML
