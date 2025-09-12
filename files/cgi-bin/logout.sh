#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh

logout_session

ACTIVE="/logout" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<'EOF'
<main>
  <h1>Logged out</h1>
  <p>You have been successfully logged out.</p>
</main>
EOF
