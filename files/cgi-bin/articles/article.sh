#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh

DB="${DB:-/var/www/localhost/db/database.db}"

not_found() {
  ACTIVE="/content" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<main role="main" aria-labelledby="not-found" aria-live="polite">
  <h1 id="not-found">Content not found</h1>
  <p>The requested content could not be found.</p>
  <p><a href="/articles" aria-label="Back to content index">&larr; Back to articles</a></p>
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

C_TITLE=$(sanitize_user_input "${C_TITLE:-Untitled}")
C_DATE=$(sanitize "${C_DATE:-}")
C_LICENCE=$(sanitize_user_input "${C_LICENCE:-}")
C_CONTENT_SAFE=$(sanitize_user_input "${C_CONTENT:-}")

if [ -z "$C_CONTENT_SAFE" ]; then
  C_CONTENT_SAFE="<em class=\"empty-content\">(No content available for this article.)</em>"
fi

if [ -n "$C_LICENCE" ]; then
  LICENSE_HTML="<p class=\"center-text license\" id=\"content-license-$C_ID\"><strong>License:</strong> $C_LICENCE</p>"
else
  LICENSE_HTML=""
fi

ADMIN=0
if validate_session; then
    ADMIN=1
fi

EDIT_BUTTON=""
if [ "$ADMIN" -eq 1 ]; then
    EDIT_BUTTON="<a href=\"/edit?id=$ID\">Edit article</a>"
fi

ACTIVE="/content" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<section role="article" aria-labelledby="content-$C_ID" aria-describedby="content-date-$C_ID content-license-$C_ID">
  <header>
    <h1 id="content-$C_ID" class="center-text" tabindex="0">$C_TITLE</h1>
    <p class="center-text" id="content-date-$C_ID" datetime="$C_DATE" aria-label="Published on $C_DATE">
      <time datetime="$C_DATE">$C_DATE</time>
    </p>
    $LICENSE_HTML
  </header>
  <article class="article-content" aria-label="Content body">
    $C_CONTENT_SAFE
  </article>
  <footer aria-label="Content footer">
    <br><br>
    $EDIT_BUTTON
    <p><a href="/articles" aria-label="Back to articles index">&larr; Back to articles</a></p>
    <br><br>
  </footer>
</section>
HTML
