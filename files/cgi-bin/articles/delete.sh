#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/redirect.sh

esc() { printf '%s' "$1" | sed "s/'/''/g"; }

if [ "$REQUEST_METHOD" != "POST" ]; then
    redirect "/articles"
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
    redirect "/articles"
    exit 0
fi

if ! validate_csrf_token "$CSRF_TOKEN"; then
    redirect "/articles"
    exit 0
fi

for id in $IDS; do
    id=$(sanitize "$id")
    sqlite3 "$DB" "
    DELETE FROM articles WHERE id='$(esc "$id")';
    DELETE FROM article_tags WHERE article_id='$(esc "$id")';
    "
done

redirect "/articles"
