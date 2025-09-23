#!/bin/sh

PASS_FILE="/var/www/localhost/htdocs/cgi-bin/password.sh"
CSRF_FILE="/var/www/localhost/htdocs/cgi-bin/partials/csrf.sh"

render_page() {
    ACTIVE="/login" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<EOF
<main>
  $1
  $2
  <form method="post" action="/cgi-bin/login.sh" autocomplete="off">
    <input type="hidden" name="csrf" value="$3" />
    <label for="password">Password</label>
    <input id="password" name="password" type="password" required autofocus />
    <button type="submit">Log in</button>
  </form>
</main>
EOF
}

if [ -f "$PASS_FILE" ]; then
    . "$PASS_FILE"
else
    ACTIVE="/login" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<'EOF'
<main>
  <h1>No password set!</h1>
  <p>Please run ./create_password.sh in the projects repo and restart the server.</p>
</main>
EOF
    exit 1
fi

DEBUG=${DEBUG:-0}

. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. "$CSRF_FILE"

read -r POST_DATA

DEBUG_MSG=''
ERROR_MSG=''

if [ -n "$POST_DATA" ]; then
    password=$(echo "$POST_DATA" | sed -n 's/.*password=\([^&]*\).*/\1/p')
    csrf_token=$(echo "$POST_DATA" | sed -n 's/.*csrf=\([^&]*\).*/\1/p')
    password=$(printf '%b' "${password//%/\\x}")
    csrf_token=$(printf '%b' "${csrf_token//%/\\x}")
    password=$(sanitize "$password")
    csrf_token=$(sanitize "$csrf_token")

    if ! validate_csrf_token "$csrf_token"; then
        ERROR_MSG='<p class="center-text">Invalid CSRF token.</p>'
    else
        user_hash=$(printf '%s' "$password" | sha256sum | awk '{print $1}')

        if [ "$user_hash" = "$HASHED_PASS" ]; then
            destroy_all_sessions
            create_session
            printf 'Status: 302 Found\r\nLocation: /\r\n\r\n'
            exit 0
        else
            ERROR_MSG='<p class="center-text">Invalid password.</p>'
        fi
    fi
fi

csrf=$(generate_csrf_token)
render_page "$DEBUG_MSG" "$ERROR_MSG" "$csrf"
