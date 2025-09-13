#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
printf 'Status: 302 Found\r\nLocation: %s\r\nContent-Type: text/html; charset=utf-8\r\n\r\n' "$GIT_PROFILE"
printf '<!doctype html><html><head><meta http-equiv="refresh" content="0;url=%s"></head><body><a href="%s">Redirecting…</a></body></html>' "$GIT_PROFILE" "$GIT_PROFILE"
