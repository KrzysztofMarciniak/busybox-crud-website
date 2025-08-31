#!/bin/sh

# Include header
. /var/www/localhost/htdocs/cgi-bin/header.sh

echo "<main>"
echo "<p>Hello from the main content!</p>"
echo "<p>Server time: $(date)</p>"
echo "<p>Your IP: $REMOTE_ADDR</p>"
echo "</main>"

# Include footer
. /var/www/localhost/htdocs/cgi-bin/footer.sh

