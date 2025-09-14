#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh

DB="${DB:-/var/www/localhost/db/database.db}"

# ensure DB exists
[ -f "$DB" ] || {
  ACTIVE="/article" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main role="main" aria-labelledby="not-found" aria-live="polite">
  <h1 id="not-found">Article not found</h1>
  <p>The requested article could not be found.</p>
  <p><a href="/articles/index.sh" aria-label="Back to article index">Back to index</a></p>
</main>
HTML
  exit 0
}

# sanitize query string and extract numeric id
QUERY_STRING=$(sanitize "${QUERY_STRING:-}")
ID=$(echo "$QUERY_STRING" | sed -n 's/.*id=\([0-9][0-9]*\).*/\1/p')
case "$ID" in
  ''|*[!0-9]*)
    ACTIVE="/article" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main role="main" aria-labelledby="not-found" aria-live="polite">
  <h1 id="not-found">Article not found</h1>
  <p>The requested article could not be found.</p>
  <p><a href="/articles/index.sh" aria-label="Back to article index">Back to index</a></p>
</main>
HTML
    exit 0
    ;;
esac

# query DB (silence sqlite errors)
row=$(sqlite3 -noheader -separator '|' "$DB" "SELECT id,title,content,date FROM articles WHERE id=$ID LIMIT 1;" 2>/dev/null)

[ -n "$row" ] || {
  ACTIVE="/article" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main role="main" aria-labelledby="not-found" aria-live="polite">
  <h1 id="not-found">Article not found</h1>
  <p>The requested article could not be found.</p>
  <p><a href="/articles/index.sh" aria-label="Back to article index">Back to index</a></p>
</main>
HTML
  exit 0
}

IFS='|' read -r A_ID A_TITLE A_CONTENT A_DATE <<EOF
$row
EOF

A_TITLE=$(sanitize "${A_TITLE:-}")
A_DATE=$(sanitize "${A_DATE:-}")

ACTIVE="/article" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<article role="article" aria-labelledby="article-$A_ID" aria-describedby="article-date-$A_ID">
  <header>
    <h1 id="article-$A_ID">$A_TITLE</h1>
    <time id="article-date-$A_ID" datetime="$A_DATE" aria-label="Published on $A_DATE">$A_DATE</time>
  </header>
  <section class="content" aria-label="Article content">
    $A_CONTENT
  </section>
  <footer aria-label="Article footer">
    <p><a href="/articles/index.sh" aria-label="Back to article index">Back to articles</a></p>
  </footer>
</article>
HTML
