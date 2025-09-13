#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
ACTIVE="/about" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<EOF
<main>
  <h1>About</h1>
  <p>$ABOUT_TEXT</p>
  <p>mail:$CONTACT_MAIL</p>
</main>
EOF
