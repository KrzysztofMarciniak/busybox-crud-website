#!/bin/sh
HEADER="/var/www/localhost/htdocs/cgi-bin/partials/header.sh"
NAV="/var/www/localhost/htdocs/cgi-bin/partials/nav.sh"
FOOTER="/var/www/localhost/htdocs/cgi-bin/partials/footer.sh"


printf 'Content-Type: text/html\r\nCache-Control: max-age=3600\r\n\r\n'

( . "$HEADER"
  . "$NAV"
  cat -
  . "$FOOTER"
) | awk 'BEGIN{ORS=""} { gsub(/[[:space:]]+/," "); gsub(/> </,"><"); print }'

