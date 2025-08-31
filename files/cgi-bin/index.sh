#!/bin/sh

# Include header
. /var/www/localhost/htdocs/cgi-bin/partials/header.sh

ACTIVE="/" . /var/www/localhost/htdocs/cgi-bin/partials/nav.sh

# Main content
cat <<EOF
<main>
  <p>Hello from the main content!</p>
</main>
EOF

# Include footer
. /var/www/localhost/htdocs/cgi-bin/partials/footer.sh

