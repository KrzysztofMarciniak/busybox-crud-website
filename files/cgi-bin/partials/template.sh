#!/bin/sh

HEADER="/var/www/localhost/htdocs/cgi-bin/partials/header.sh"
NAV="/var/www/localhost/htdocs/cgi-bin/partials/nav.sh"
FOOTER="/var/www/localhost/htdocs/cgi-bin/partials/footer.sh"

. "$HEADER"
. "$NAV"
cat -
. "$FOOTER"

