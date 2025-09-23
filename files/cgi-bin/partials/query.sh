#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_decode.sh

get_query_param() {
    key="$1"
    qs="$2"
    default="${3:-}"
    if [ -z "$key" ] || [ -z "$qs" ]; then
        printf "%s" "$default"
        return
    fi
    value=$(printf '%s\n' "$qs" | tr '&' '\n' | awk -F= -v k="$key" '$1==k { print $2; exit }')
    if [ -n "$value" ]; then
        decoded=$(url_decode "$value")
        sanitized=$(sanitize "$decoded")
        printf '%s' "$sanitized"
    else
        printf "%s" "$default"
    fi
}
