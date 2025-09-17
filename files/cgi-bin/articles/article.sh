#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh

DB="${DB:-/var/www/localhost/db/database.db}"

not_found() {
  ACTIVE="/content" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main role="main" aria-labelledby="not-found" aria-live="polite">
  <h1 id="not-found">Content not found</h1>
  <p>The requested content could not be found.</p>
  <p><a href="/articles" aria-label="Back to content index">Back to index</a></p>
</main>
HTML
  exit 0
}

[ -f "$DB" ] || not_found

QUERY_STRING=$(sanitize "${QUERY_STRING:-}")
ID=$(echo "$QUERY_STRING" | sed -n 's/.*id=\([0-9][0-9]*\).*/\1/p')
case "$ID" in
  ''|*[!0-9]*) not_found ;;
esac

row=$(sqlite3 -noheader -separator '|' "$DB" "SELECT id,title,content,date,licence FROM articles WHERE id=$ID LIMIT 1;" 2>/dev/null)
[ -n "$row" ] || not_found

IFS='|' read -r C_ID C_TITLE C_CONTENT C_DATE C_LICENCE <<EOF
$row
EOF

C_TITLE=$(sanitize "${C_TITLE:-}")
C_DATE=$(sanitize "${C_DATE:-}")
C_LICENCE=$(sanitize "${C_LICENCE:-}")

if [ -n "$C_LICENCE" ]; then
  LICENSE_HTML="<p class=\"center-text license\" id=\"content-license-$C_ID\">License: $C_LICENCE</p>"
else
  LICENSE_HTML=""
fi

ACTIVE="/content" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<section role="document" aria-labelledby="content-$C_ID" aria-describedby="content-date-$C_ID">
  <header>
    <h1 id="content-$C_ID" class="center-text">$C_TITLE</h1>
    <p class="center-text" id="content-date-$C_ID" datetime="$C_DATE" aria-label="Published on $C_DATE">$C_DATE</p>
    $LICENSE_HTML
  </header>
  <div class="article-content" aria-label="Content body">
       <p>
          $C_CONTENT
       </p>
  </div>
  <footer aria-label="Content footer">
    <p><a href="/articles" aria-label="Back to content index">Back to articles</a></p>
  </footer>
</section>
HTML
