#!/bin/sh

# Source partials
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=30
SEP=$'\x1F'

# Parse and sanitize page
PAGE=1
if [ -n "${QUERY_STRING:-}" ]; then
  for kv in $(printf '%s' "$QUERY_STRING" | tr '&' ' '); do
    case "$kv" in
      page=*) v=${kv#page=} ; PAGE=$(sanitize "$v") ; break ;;
    esac
  done
fi
case "$PAGE" in ''|*[!0-9]*|0) PAGE=1 ;; esac

OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# Total tags and pages
total_tags=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM tags;")
case "$total_tags" in ''|*[!0-9]*) total_tags=0 ;; esac
total_pages=$(( (total_tags + PER_PAGE - 1) / PER_PAGE ))
[ "$total_pages" -lt 1 ] && total_pages=1
[ "$PAGE" -gt "$total_pages" ] && PAGE="$total_pages"

# Fetch tag list
tags=$(sqlite3 -noheader -separator "$SEP" "$DB" "
SELECT tag FROM tags
ORDER BY tag ASC
LIMIT $PER_PAGE OFFSET $OFFSET;
")

# Helpers
html_escape() {
  printf '%s' "$1" | sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/\"/\&quot;/g' \
    -e "s/'/&#39;/g"
}
url_encode_simple() {
  printf '%s' "$1" | sed -e 's/ /+/g' -e 's/\"/%22/g' -e "s/'/%27/g" -e 's/&/%26/g'
}

# Render tag columns
col1="" col2="" col3=""
i=0
while IFS= read -r t || [ -n "$t" ]; do
  [ -z "$t" ] && continue
  i=$((i+1))
  t_s=$(sanitize "$t")
  t_esc=$(html_escape "$t_s")
  link=$(url_encode_simple "$t_s")
  row="<a href=\"/tag?search=${link}&page=1\">${t_esc}</a><br>"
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

# Build smart pagination
nav_parts=""
if [ "$PAGE" -gt 1 ]; then
  nav_parts="${nav_parts}<a href=\"/tags?page=1\">&laquo; First</a> | "
  prev=$((PAGE - 1))
  nav_parts="${nav_parts}<a href=\"/tags?page=$prev\">&lsaquo; Previous</a>"
fi

show_pages=7
start_page=$((PAGE - show_pages / 2))
[ "$start_page" -lt 1 ] && start_page=1
end_page=$((start_page + show_pages - 1))
[ "$end_page" -gt "$total_pages" ] && end_page=$total_pages

if [ "$start_page" -lt "$PAGE" ] && [ "$total_pages" -gt 1 ]; then
  nav_parts="${nav_parts} | "
fi

for p in $(seq "$start_page" "$end_page"); do
  if [ "$p" -eq "$PAGE" ]; then
    nav_parts="${nav_parts}<span class=\"active-page\">$p</span>"
  else
    nav_parts="${nav_parts}<a href=\"/tags?page=$p\">$p</a>"
  fi
  [ "$p" -lt "$end_page" ] && nav_parts="${nav_parts} "
done

if [ "$PAGE" -lt "$total_pages" ]; then
  nav_parts="${nav_parts} | "
  next=$((PAGE + 1))
  nav_parts="${nav_parts}<a href=\"/tags?page=$next\">Next &rsaquo;</a> | "
  nav_parts="${nav_parts}<a href=\"/tags?page=$total_pages\">Last &raquo;</a>"
fi

[ -n "$nav_parts" ] && nav="<div class=\"pagination\">$nav_parts</div>"

# Final render
ACTIVE="/tags" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<p> Page $PAGE of $total_pages </p>
<main class="index-grid" aria-label="Tag list">
  <div class="col" aria-label="Column 1">$col1</div>
  <div class="col" aria-label="Column 2">$col2</div>
  <div class="col" aria-label="Column 3">$col3</div>
</main>
<br><br>
$nav
<br><br>
HTML
