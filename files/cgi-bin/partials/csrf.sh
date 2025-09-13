#!/bin/sh
CSRF_DB="/var/www/localhost/db/csrf.db"

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh

esc() { printf '%s' "$1" | sed "s/'/''/g"; }

generate_csrf_token() {
    csrf_id=$(get_csrf_id)
    token=$(head -c 32 /dev/urandom | sha256sum | awk '{print $1}')
    now=$(date +%s)
    sqlite3 "$CSRF_DB" "INSERT OR REPLACE INTO csrf_tokens (csrf_id, token, created_at) VALUES ('$(esc "$csrf_id")','$(esc "$token")',$now);"
    printf '%s' "$token"
}

create_csrf_id() {
    # return cookie or create new
    cookie=$(echo "$HTTP_COOKIE" | tr ';' '\n' | sed 's/^ *//;s/ *$//' | awk -F= '$1=="csrf_id"{print $2; exit}')
    cookie=$(sanitize "$cookie")
    if [ -n "$cookie" ]; then
        printf '%s' "$cookie"
        return 0
    fi
    csrf_id=$(head -c 16 /dev/urandom | sha256sum | awk '{print $1}')
    printf '%s' "$csrf_id"
}

validate_csrf_token() {
    csrf_id=$(get_csrf_id)
    csrf_id=$(sanitize "$csrf_id")
    stored=$(sqlite3 "$CSRF_DB" "SELECT token FROM csrf_tokens WHERE csrf_id='$(esc "$csrf_id")' LIMIT 1;")
    [ "$1" = "$stored" ]
}
