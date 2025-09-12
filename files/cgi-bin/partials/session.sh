#!/bin/sh
DB="/var/www/localhost/db/database.db"

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
# generate random session ID
new_session() {
    # 32-byte hex
    printf '%s' "$(head -c 24 /dev/urandom | xxd -p)"
}

create_session() {
    sid=$(new_session)
    now=$(date +%s)
    expire=$((now + 3600))  # 1 hour

    # attempt insertion, capture exit code and error
    if ! output=$(sqlite3 "$DB" "INSERT INTO sessions (id, created_at, expires_at) VALUES ('$sid', '$now', '$expire');" 2>&1); then
        echo "Status: 500 Internal Server Error"
        echo "Content-Type: text/plain"
        echo
        echo "Failed to create session."
        exit 1
    fi

    # success
    echo "Set-Cookie: session=$sid; Path=/; HttpOnly"
}

# validate session
validate_session() {
    sid=$(echo "$HTTP_COOKIE" | sed -n 's/.*session=\([^;]*\).*/\1/p')
    sid=$(sanitize "$sid")
    now=$(date +%s)
    valid=$(sqlite3 "$DB" "SELECT COUNT(*) FROM sessions WHERE id='$sid' AND expires_at > $now;")
    if [ "$valid" -eq 1 ]; then
        return 0
    else
        return 1
    fi
}

# destroy session
destroy_all_sessions() {
    sqlite3 "$DB" "DELETE FROM sessions;"
    echo "Set-Cookie: session=; Path=/; HttpOnly; Max-Age=0"
}
