#!/bin/sh
echo "Content-type: text/html"
echo

. /var/www/localhost/htdocs/cgi-bin/partials/header.sh

ACTIVE="/403" . /var/www/localhost/htdocs/cgi-bin/partials/nav.sh

cat <<EOF
<main>
  <h1>403</h1>
  <p>You don't have permission to access this page.</p>
  <p><a href="/">Return Home</a></p>
</main>
EOF

. /var/www/localhost/htdocs/cgi-bin/partials/footer.sh

