#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh

DB="${DB:-/var/www/localhost/db/database.db}"

not_found() {
  ACTIVE="/tags" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main role="main" aria-labelledby="not-found" aria-live="polite">
  <h1 id="not-found">No matching tags</h1>
  <p>The requested tag or related articles could not be found.</p>
  <p><a href="/tags" aria-label="Back to tag index">Back to tags</a></p>
</main>
HTML
  exit 0
}

[ -f "$DB" ] || not_found

QUERY_STRING=$(sanitize "${QUERY_STRING:-}")
TAG=$(echo "$QUERY_STRING" | sed -n 's/.*search=\([^&]*\).*/\1/p')
TAG=$(echo "$TAG" | tr '+' ' ')

if [ -z "$TAG" ]; then
  tags=$(sqlite3 -noheader -separator '|' "$DB" "SELECT id,tag FROM tags ORDER BY tag ASC;" 2>/dev/null)
  [ -n "$tags" ] || not_found
  ACTIVE="/tags" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<section role="region" aria-labelledby="tag-index">
  <header>
    <h1 id="tag-index" class="center-text">All Tags</h1>
  </header>
  <ul class="tag-list">
$(echo "$tags" | while IFS='|' read -r ID NAME; do
  NAME=$(sanitize "$NAME")
  printf '    <li><a href="/tags?search=%s" aria-label="View articles tagged %s">%s</a></li>\n' "$NAME" "$NAME" "$NAME"
done)
  </ul>
</section>
HTML
  exit 0
fi

rows=$(sqlite3 -noheader -separator '|' "$DB" "
SELECT a.id,a.title,a.date
FROM articles a
JOIN article_tags at ON a.id=at.article_id
JOIN tags t ON at.tag_id=t.id
WHERE t.tag LIKE '%$TAG%'
ORDER BY a.date DESC;
" 2>/dev/null)

[ -n "$rows" ] || not_found

ACTIVE="/tags" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<section role="region" aria-labelledby="tag-results">
  <header>
    <h1 id="tag-results" class="center-text">Results for tag: $TAG</h1>
  </header>
  <ul class="article-list">
$(echo "$rows" | while IFS='|' read -r ID TITLE DATE; do
  TITLE=$(sanitize "$TITLE")
  DATE=$(sanitize "$DATE")
  printf '    <li><a href="/articles?id=%s" aria-label="Read %s">%s</a> <time datetime="%s">%s</time></li>\n' "$ID" "$TITLE" "$TITLE" "$DATE" "$DATE"
done)
  </ul>
  <footer>
    <p><a href="/tags" aria-label="Back to tags index">Back to tags</a></p>
  </footer>
</section>
HTML
