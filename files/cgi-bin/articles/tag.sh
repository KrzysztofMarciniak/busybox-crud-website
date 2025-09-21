#!/bin/sh

# Source partials
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=10
SEP=$'\x1F'

# Helper: GET query param by name
get_query_param() {
    # Usage: get_query_param "name" "$QUERY_STRING"
    key="$1"
    qs="$2"
    printf "%s\n" "$qs" | tr '&' '\n' | awk -F= -v k="$key" '$1==k{print $2; exit}'
}

# Parse and sanitize search + page
raw_search=$(get_query_param "search" "$QUERY_STRING")
SEARCH=$(sanitize "$raw_search")

[ -z "$SEARCH" ] && {
    echo "Status: 303 See Other"
    echo "Location: /tags"
    echo ""
    exit 0
}

raw_page=$(get_query_param "page" "$QUERY_STRING")
PAGE=$(sanitize "${raw_page:-1}")
case "$PAGE" in
    ''|*[!0-9]*) PAGE=1 ;;
esac

# SQL escape for tag search
TAG_SQL=$(printf '%s' "$SEARCH" | sed "s/'/''/g")
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# Fetch matching articles with tags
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

# Count total matching articles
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

# Count lines (articles) returned
lines=$(printf '%s\n' "$articles" | awk 'NF{c++} END{print c+0}')
half=$(( (lines + 1) / 2 ))

col1=""
col2=""
i=0

# HTML escape helpers
html_escape() {
  printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' \
                        -e 's/"/\&quot;/g' -e "s/'/&#39;/g"
}

url_encode_simple() {
  printf '%s' "$1" | sed -e 's/ /+/g' -e 's/"/%22/g' -e "s/'/%27/g" -e 's/&/%26/g'
}

# Render article rows
while IFS="$SEP" read -r id title date tags; do
    [ -z "$id" ] && continue
    i=$((i+1))
    t=$(html_escape "$(sanitize "$title")")
    d=$(html_escape "$(sanitize "$date")")
    tags_html=""
    if [ -n "$tags" ]; then
        tags_html="<small class=\"tags\">$(printf '%s' "$tags" | awk -F', ' \
          '{for (i=1;i<=NF;i++) printf "<a href=\"/tag?search=%s&amp;page=1\" class=\"tag\">%s</a>%s", $i, $i, (i<NF?" ":"") }')</small>"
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

# Build pagination
nav_parts=""
search_enc=$(url_encode_simple "$SEARCH")

if [ "$PAGE" -gt 1 ]; then
    nav_parts="${nav_parts}<a href=\"/tag?search=$search_enc&amp;page=1\">&laquo; First</a> | "
    prev=$((PAGE - 1))
    nav_parts="${nav_parts}<a href=\"/tag?search=$search_enc&amp;page=$prev\">&lsaquo; Previous</a>"
fi

show_pages=10
start_page=$((PAGE - show_pages/2))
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
        nav_parts="${nav_parts}<a href=\"/tag?search=$search_enc&amp;page=$p\">$p</a>"
    fi
    [ "$p" -lt "$end_page" ] && nav_parts="${nav_parts} "
done

if [ "$PAGE" -lt "$total_pages" ]; then
    nav_parts="${nav_parts} | "
    next=$((PAGE + 1))
    nav_parts="${nav_parts}<a href=\"/tag?search=$search_enc&amp;page=$next\">Next &rsaquo;</a> | "
    nav_parts="${nav_parts}<a href=\"/tag?search=$search_enc&amp;page=$total_pages\">Last &raquo;</a>"
fi

[ -n "$nav_parts" ] && nav="<div class=\"pagination\">$nav_parts</div>"

# Render final HTML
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
