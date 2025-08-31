#!/bin/sh

# Include header
. /var/www/localhost/htdocs/cgi-bin/partials/header.sh

PAGE_TITLE="..." ACTIVE="/" . /var/www/localhost/htdocs/cgi-bin/partials/nav.sh

# Main content
cat <<EOF
<main>
  <p>Hello from the main content!</p>
  <p>Server time: $(date)</p>
  <p>Your IP: $REMOTE_ADDR</p>
</main>
EOF

# Include footer
. /var/www/localhost/htdocs/cgi-bin/partials/footer.sh

