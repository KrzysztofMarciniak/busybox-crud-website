#!/bin/sh
echo "Content-type: text/html"
echo

# Source partials
. /var/www/localhost/htdocs/cgi-bin/partials/header.sh

# Set active nav based on query string
CODE=${QUERY_STRING#code=}
case "$CODE" in
  404)
    ACTIVE="/404"
    TITLE="404 - Page Not Found"
    MESSAGE="This page does not exist."
    ;;
  403)
    ACTIVE="/403"
    TITLE="403 - Forbidden"
    MESSAGE="You don’t have permission to access this page."
    ;;
  *)
    ACTIVE="/error"
    TITLE="Error"
    MESSAGE="An unknown error occurred."
    ;;
esac

. /var/www/localhost/htdocs/cgi-bin/partials/nav.sh

cat <<EOF
<main>
  <h1>$TITLE</h1>
  <p>$MESSAGE</p>
  <p><a href="/">Return Home</a></p>
</main>
EOF

. /var/www/localhost/htdocs/cgi-bin/partials/footer.sh
