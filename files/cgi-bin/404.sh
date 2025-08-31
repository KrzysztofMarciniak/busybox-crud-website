#!/bin/sh
echo "Content-type: text/html"
echo

. /var/www/localhost/htdocs/cgi-bin/partials/header.sh

ACTIVE="/404" . /var/www/localhost/htdocs/cgi-bin/partials/nav.sh

cat <<EOF
<main>
  <h1>404</h1>
  <p>This page does not exist.</p>
  <p><a href="/">Return Home</a></p>
</main>
EOF

. /var/www/localhost/htdocs/cgi-bin/partials/footer.sh

