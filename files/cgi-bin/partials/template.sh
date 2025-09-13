#!/bin/sh

HEADER="/var/www/localhost/htdocs/cgi-bin/partials/header.sh"
NAV="/var/www/localhost/htdocs/cgi-bin/partials/nav.sh"
FOOTER="/var/www/localhost/htdocs/cgi-bin/partials/footer.sh"

# load helpers needed to create csrf id
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

# parse cookies
CSRF_COOKIE=$(echo "$HTTP_COOKIE" | tr ';' '\n' | sed 's/^ *//;s/ *$//' | awk -F= '$1=="csrf_id"{print $2; exit}')
THEME_COOKIE=$(echo "$HTTP_COOKIE" | tr ';' '\n' | sed 's/^ *//;s/ *$//' | awk -F= '$1=="theme"{print $2; exit}')

# prepare headers
HEADERS="Content-Type: text/html\r\nCache-Control: max-age=3600"

if [ -z "$CSRF_COOKIE" ]; then
    CSRF_ID=$(create_csrf_id)
    HEADERS="$HEADERS\r\nSet-Cookie: csrf_id=$CSRF_ID; Path=/; HttpOnly"
fi

if [ -z "$THEME_COOKIE" ]; then
    HEADERS="$HEADERS\r\nSet-Cookie: theme=dark; Path=/;"
fi

# emit headers and body
printf '%b\r\n\r\n' "$HEADERS"

( . "$HEADER"
  . "$NAV"
  cat -
  . "$FOOTER"
) | awk 'BEGIN{ORS=""} { gsub(/[[:space:]]+/," "); gsub(/> </,"><"); print }'
