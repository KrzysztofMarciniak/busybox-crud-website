#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh

esc() { printf '%s' "$1" | sed "s/'/''/g"; }

if [ "$REQUEST_METHOD" != "POST" ]; then
    printf "Status: 405 Method Not Allowed\r\nContent-Type: text/plain\r\n\r\n"
    printf "Only POST requests are allowed.\n"
    exit 0
fi

read -r POST_DATA </dev/stdin
CSRF_TOKEN=
IDS=
for pair in $(printf '%s' "$POST_DATA" | tr '&' '\n'); do
    key=${pair%%=*}
    val=${pair#*=}
    case "$key" in
        csrf) CSRF_TOKEN=$(sanitize "$val") ;;
        id)   IDS="${IDS}${val} " ;;
    esac
done

if [ -z "$CSRF_TOKEN" ] || [ -z "$IDS" ]; then
    printf "Status: 400 Bad Request\r\nContent-Type: text/plain\r\n\r\n"
    printf "Missing csrf token or article ids.\n"
    exit 0
fi

ADMIN=0
if validate_session; then ADMIN=1; fi
if [ "$ADMIN" -ne 1 ]; then
    printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\n"
    printf "You do not have permission to delete articles.\n"
    exit 0
fi

if ! validate_csrf_token "$CSRF_TOKEN"; then
    printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\n"
    printf "Invalid CSRF token.\n"
    exit 0
fi

for id in $IDS; do
    id=$(sanitize "$id")
    sqlite3 "$DB" "
    DELETE FROM articles WHERE id='$(esc "$id")';
    DELETE FROM article_tags WHERE article_id='$(esc "$id")';
    "
done

printf "Status: 303 See Other\r\nLocation: /articles/index.sh\r\n\r\n"
