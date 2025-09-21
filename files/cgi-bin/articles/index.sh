#!/bin/sh

# Source partials
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

DB="${DB:-/var/www/localhost/db/database.db}"

# Helper: GET query param by name
get_query_param() {
    # Usage: get_query_param "name" "$QUERY_STRING"
    key="$1"
    qs="$2"
    printf "%s\n" "$qs" | tr '&' '\n' | awk -F= -v k="$key" '$1==k{print $2; exit}'
}

# Extract and sanitize page number
raw_page=$(get_query_param "page" "$QUERY_STRING")
PAGE=$(sanitize "${raw_page:-1}")
case "$PAGE" in
    ''|*[!0-9]*) PAGE=1 ;;
esac

PER_PAGE=10

# Compute total_articles and total_pages
total_articles=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM articles;")
total_pages=$(( (total_articles + PER_PAGE - 1) / PER_PAGE ))
[ "$total_pages" -lt 1 ] && total_pages=1

# Clamp PAGE within valid range
[ "$PAGE" -gt "$total_pages" ] && PAGE="$total_pages"
[ "$PAGE" -lt 1 ] && PAGE=1

OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# Fetch articles with tags, grouped and ordered
articles=$(sqlite3 -noheader -separator '|' "$DB" "
SELECT a.id,
       a.title,
       a.date,
       IFNULL(GROUP_CONCAT(t.tag, ', '), '')
FROM articles a
LEFT JOIN article_tags at ON a.id=at.article_id
LEFT JOIN tags t ON at.tag_id=t.id
GROUP BY a.id
ORDER BY a.date DESC
LIMIT $PER_PAGE OFFSET $OFFSET;
")

# Count lines (articles) returned
lines=$(printf '%s\n' "$articles" | awk 'NF{c++} END{print c+0}')
half=$(( (lines + 1) / 2 ))

# Admin/session logic
ADMIN=0
if validate_session; then
    ADMIN=1
    CSRF_TOKEN=$(generate_csrf_token)
fi

col1=""
col2=""
i=0

# Article row rendering
while IFS='|' read -r id title date tags; do
    [ -z "$id" ] && continue
    i=$((i+1))
    t=$(sanitize "$title")
    d=$(sanitize "$date")
    tags_html=""
    if [ -n "$tags" ]; then
        tags_html="<small class=\"tags\">$(printf '%s' "$tags" | awk -F', ' '{for (i=1;i<=NF;i++) printf "<a href=\"/tag?search=%s\" class=\"tag\">%s</a>%s", $i, $i, (i<NF?" ":"") }')</small>"
    fi
    if [ "$ADMIN" -eq 1 ]; then
        row="<label class=\"article-row\"><input type=\"checkbox\" name=\"id\" value=\"$id\"> <a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>$tags_html</label>"
    else
        row="<div class=\"article-row\"><a href=\"/article?id=$id\">$t</a><span class=\"date\">$d</span>$tags_html</div>"
    fi
    if [ "$i" -le "$half" ]; then
        col1="${col1}${row}"
    else
        col2="${col2}${row}"
    fi
done <<EOF
$articles
EOF

# Improved pagination navigation
nav_parts=""
if [ "$PAGE" -gt 1 ]; then
    nav_parts="${nav_parts}<a href=\"/articles?page=1\">&laquo; First</a> | "
    prev=$((PAGE - 1))
    nav_parts="${nav_parts}<a href=\"/articles?page=$prev\">&lsaquo; Previous</a>"
fi

# Page number links (up to 7 for context)
show_pages=7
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
        nav_parts="${nav_parts}<a href=\"/articles?page=$p\">$p</a>"
    fi
    [ "$p" -lt "$end_page" ] && nav_parts="${nav_parts} "
done

if [ "$PAGE" -lt "$total_pages" ]; then
    nav_parts="${nav_parts} | "
    next=$((PAGE + 1))
    nav_parts="${nav_parts}<a href=\"/articles?page=$next\">Next &rsaquo;</a> | "
    nav_parts="${nav_parts}<a href=\"/articles?page=$total_pages\">Last &raquo;</a>"
fi

[ -n "$nav_parts" ] && nav="<div class=\"pagination\">${nav_parts}</div>"

# Render HTML with improved accessibility and structure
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
<a href="/tags/manage">Manage tags</a>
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
