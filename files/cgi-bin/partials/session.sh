#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh

new_session() {
    printf '%s' "$(head -c 24 /dev/urandom | xxd -p)"
}

show_500() {
    MSG="${1:-Internal Server Error}"
    echo "Status: 500 Internal Server Error"
    echo "Content-Type: text/html"
    echo
    cat <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>500 Internal Server Error</title>
</head>
<body>
<main>
  <h1>500 Internal Server Error</h1>
  <p>$MSG</p>
</main>
</body>
</html>
HTML
}

create_session() {
    sid=$(new_session)
    now=$(date +%s)
    expire=$((now + 3600))
    if ! sqlite3 "$DB" "INSERT INTO sessions (id, created_at, expires_at) VALUES ('$sid', '$now', '$expire');" 2>/dev/null; then
        show_500 "Failed to create session."
        exit 1
    fi
    echo "Set-Cookie: session=$sid; Path=/; HttpOnly"
}

validate_session() {
    sid=$(echo "$HTTP_COOKIE" | sed -n 's/.*session=\([^;]*\).*/\1/p')
    sid=$(sanitize "$sid")
    now=$(date +%s)
    valid=$(sqlite3 "$DB" "SELECT COUNT(*) FROM sessions WHERE id='$sid' AND expires_at > $now;" 2>/dev/null)
    [ "$valid" -eq 1 ]
}

logout_session() {
    sid=$(echo "$HTTP_COOKIE" | sed -n 's/.*session=\([^;]*\).*/\1/p')
    sid=$(sanitize "$sid")
    if ! sqlite3 "$DB" "DELETE FROM sessions WHERE id='$sid';" 2>/dev/null; then
        show_500 "Failed to logout session."
        exit 1
    fi
}

destroy_all_sessions() {
    if ! sqlite3 "$DB" "DELETE FROM sessions;" 2>/dev/null; then
        show_500 "Failed to destroy sessions."
        exit 1
    fi
    echo "Set-Cookie: session=; Path=/; HttpOnly; Max-Age=0"
}
