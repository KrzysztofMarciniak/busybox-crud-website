#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=30
SEP=$'\x1F'

# parse search
SEARCH=""
for kv in $(printf '%s' "${QUERY_STRING:-}" | tr '&' ' '); do
  case "$kv" in
    search=*) SEARCH=$(sanitize "${kv#search=}") ;;
  esac
done

# redirect if empty
[ -z "$SEARCH" ] && {
  echo "Status: 303 See Other"
  echo "Location: /tags"
  echo ""
  exit 0
}

# parse page
PAGE=1
for kv in $(printf '%s' "${QUERY_STRING:-}" | tr '&' ' '); do
  case "$kv" in
    page=*) v=${kv#page=} ; PAGE=$(sanitize "$v") ;;
  esac
done
case "$PAGE" in ''|*[!0-9]*|0) PAGE=1 ;; esac
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# fetch articles with the tag
TAG_SQL=$(printf '%s' "$SEARCH" | sed "s/'/''/g")
articles=$(sqlite3 -noheader -separator "$SEP" "$DB" <<SQL
SELECT a.id, a.title, a.date,
       IFNULL((SELECT GROUP_CONCAT(t.tag, ', ')
               FROM tags t
               JOIN article_tags at ON t.id=at.tag_id
               WHERE at.article_id = a.id), '')
FROM articles a
WHERE a.id IN (
    SELECT at.article_id
    FROM article_tags at
    JOIN tags t ON at.tag_id = t.id
    WHERE t.tag LIKE '%$TAG_SQL%'
)
ORDER BY a.date DESC
LIMIT $PER_PAGE OFFSET $OFFSET;
SQL
)

total_articles=$(sqlite3 -noheader "$DB" <<SQL
SELECT COUNT(*)
FROM articles a
WHERE a.id IN (
    SELECT at.article_id
    FROM article_tags at
    JOIN tags t ON at.tag_id = t.id
    WHERE t.tag LIKE '%$TAG_SQL%'
);
SQL
)
case "$total_articles" in ''|*[!0-9]*) total_articles=0 ;; esac
total_pages=$(( (total_articles + PER_PAGE - 1) / PER_PAGE ))

html_escape() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g' -e "s/'/&#39;/g"; }
url_encode_simple() { printf '%s' "$1" | sed -e 's/ /+/g' -e 's/\"/%22/g' -e "s/'/%27/g" -e 's/&/%26/g'; }

col1="" col2="" col3=""
i=0
while IFS="$SEP" read -r id title date tags || [ -n "$id" ]; do
  [ -z "$id" ] && continue
  i=$((i+1))
  id_s=$(sanitize "$id")
  title_s=$(html_escape "$(sanitize "$title")")
  date_s=$(html_escape "$(sanitize "$date")")
  tags_s=$(sanitize "$tags")

  tags_html=""
  if [ -n "$tags_s" ]; then
      tags_html="<small class=\"tags\">"
      first=1
      IFS=','; set -f
      for rawtag in $tags_s; do
          tag_trim=$(printf '%s' "$rawtag" | sed -e 's/^ *//' -e 's/ *$//')
          tag_esc=$(html_escape "$tag_trim")
          tag_link=$(url_encode_simple "$tag_trim")
          [ "$first" -ne 1 ] && tags_html="$tags_html "
          tags_html="$tags_html<a href=\"/tag?search=${tag_link}&page=1\" class=\"tag\">${tag_esc}</a>"
          first=0
      done
      set +f
      tags_html="$tags_html</small>"
  fi

  row="<div class=\"article-row\"><a href=\"/article?id=$(html_escape "$id_s")\">$title_s</a><span class=\"date\">$date_s</span>$tags_html</div>"

  if [ "$i" -le 10 ]; then
    col1="$col1$row"
  elif [ "$i" -le 20 ]; then
    col2="$col2$row"
  else
    col3="$col3$row"
  fi
done <<EOF
$articles
EOF

nav=""
if [ "$PAGE" -gt 1 ]; then
  nav="<a href=\"/tag?search=$(url_encode_simple "$SEARCH")&page=$((PAGE-1))\">&laquo; Previous</a>"
fi
if [ "$PAGE" -lt "$total_pages" ]; then
  [ -n "$nav" ] && nav="${nav} | "
  nav="${nav}<a href=\"/tag?search=$(url_encode_simple "$SEARCH")&page=$((PAGE+1))\">Next &raquo;</a>"
fi
[ -n "$nav" ] && nav="<div class=\"pagination\">$nav</div>"

ACTIVE="/tag" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<p> page: $PAGE </p>
<main class="index-grid">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
  <div class="col">$col3</div>
</main>
<br><br>
$nav
<br><br>
HTML

