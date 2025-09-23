#!/bin/sh

# Source partials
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
PER_PAGE=10
SEP=$'\x1F'

SEARCH=$(get_query_param "search" "$QUERY_STRING")

[ -z "$SEARCH" ] && {
    redirect "/tags"
    exit 0
}

PAGE=$(get_query_param "page" "$QUERY_STRING")
case "$PAGE" in
    ''|*[!0-9]*) PAGE=1 ;;
esac

TAG_SQL=$(printf '%s' "$SEARCH" | sed "s/'/''/g")
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

articles=$(sqlite3 -noheader -separator "$SEP" "$DB" "
SELECT a.id, a.title, a.date,
       IFNULL(GROUP_CONCAT(t.tag, ', '), '')
FROM articles a
JOIN article_tags at ON a.id=at.article_id
JOIN tags t ON at.tag_id=t.id
WHERE t.tag LIKE '%$TAG_SQL%'
GROUP BY a.id
ORDER BY a.date DESC
LIMIT $PER_PAGE OFFSET $OFFSET;
")

total_articles=$(sqlite3 -noheader "$DB" "
SELECT COUNT(DISTINCT a.id)
FROM articles a
JOIN article_tags at ON a.id=at.article_id
JOIN tags t ON at.tag_id=t.id
WHERE t.tag LIKE '%$TAG_SQL%';
")
case "$total_articles" in ''|*[!0-9]*) total_articles=0 ;; esac
total_pages=$(( (total_articles + PER_PAGE - 1) / PER_PAGE ))
[ "$total_pages" -lt 1 ] && total_pages=1
[ "$PAGE" -gt "$total_pages" ] && PAGE="$total_pages"

lines=$(printf '%s\n' "$articles" | awk 'NF{c++} END{print c+0}')
half=$(( (lines + 1) / 2 ))

col1=""
col2=""
i=0

while IFS="$SEP" read -r id title date tags; do
    [ -z "$id" ] && continue
    i=$((i+1))
    t=$(html_escape "$(sanitize "$title")")
    d=$(html_escape "$(sanitize "$date")")
    tags_html=""
    if [ -n "$tags" ]; then
        tags_html="<small class=\"tags\">$(printf '%s' "$tags" | awk -F', ' \
          '{for (i=1;i<=NF;i++) printf \"<a href=\\\"/tag?search=%s&amp;page=1\\\" class=\\\"tag\\\">%s</a>%s\", $i, $i, (i<NF?\" \":\"\") }')</small>"
    fi
    row="<div class=\"article-row\"><a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>$tags_html</div>"
    if [ "$i" -le "$half" ]; then
        col1="${col1}${row}"
    else
        col2="${col2}${row}"
    fi
done <<EOF
$articles
EOF

render_pagination "/tag" "search" "$SEARCH" "$PAGE" "$total_pages" 10
nav="$PAGINATION_HTML"

ACTIVE="/tag" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<p>Tag: <strong>$(html_escape "$SEARCH")</strong> — Page $PAGE of $total_pages</p>
<main class="index-grid" aria-label="Articles tagged with $(html_escape "$SEARCH")">
  <div class="col">$col1</div>
  <div class="col">$col2</div>
</main>
<br><br>
$nav
<br><br>
HTML
