#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=30
SEP=$'\x1F'

# parse PAGE robustly (no subshell)
PAGE=1
if [ -n "${QUERY_STRING:-}" ]; then
  for kv in $(printf '%s' "$QUERY_STRING" | tr '&' ' '); do
    case "$kv" in
      page=*) v=${kv#page=} ; PAGE=$(sanitize "$v") ; break ;;
    esac
  done
fi
case "$PAGE" in
  ''|*[!0-9]*|0) PAGE=1 ;;
esac
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# fetch tags
tags=$(sqlite3 -noheader -separator "$SEP" "$DB" <<SQL
SELECT tag FROM tags
ORDER BY tag ASC
LIMIT $PER_PAGE OFFSET $OFFSET;
SQL
)

total_tags=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM tags;")
case "$total_tags" in ''|*[!0-9]*) total_tags=0 ;; esac
total_pages=$(( (total_tags + PER_PAGE - 1) / PER_PAGE ))
html_escape() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g' -e "s/'/&#39;/g"; }
url_encode_simple() { printf '%s' "$1" | sed -e 's/ /+/g' -e 's/\"/%22/g' -e "s/'/%27/g" -e 's/&/%26/g'; }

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

nav=""
if [ "$PAGE" -gt 1 ]; then
  nav="<a href=\"/tags?page=$((PAGE-1))\">&laquo; Previous</a>"
fi
if [ "$PAGE" -lt "$total_pages" ]; then
  [ -n "$nav" ] && nav="${nav} | "
  nav="${nav}<a href=\"/tags?page=$((PAGE+1))\">Next &raquo;</a>"
fi
[ -n "$nav" ] && nav="<div class=\"pagination\">$nav</div>"

ACTIVE="/tags" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<p> page $PAGE </p>
<main class="index-grid">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
  <div class="col">$col3</div>
</main>
<br><br>
$nav
<br><br>
HTML

