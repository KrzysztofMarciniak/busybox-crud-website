#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
ACTIVE="/about" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<EOF
<main id="about" role="main" aria-labelledby="about-heading" tabindex="-1">
  <h1 class="center-text" id="about-heading">About</h1>
  <p id="about-text">$ABOUT_TEXT</p>
  <p>Contact: <a href="mailto:$CONTACT_MAIL" aria-label="Email $PAGE_TITLE">$CONTACT_MAIL</a></p>
</main>
EOF
