#!/bin/sh

PASS_FILE="/var/www/localhost/htdocs/cgi-bin/password.sh"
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

# set DEBUG=1 in environment to enable
DEBUG=${DEBUG:-0}

. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh

read -r POST_DATA

DEBUG_MSG=''
ERROR_MSG=''

if [ -n "$POST_DATA" ]; then
    password=$(echo "$POST_DATA" | sed -n 's/.*password=\([^&]*\).*/\1/p')
    password=$(printf '%b' "${password//%/\\x}")
    password=$(sanitize "$password")

    if [ "$DEBUG" -eq 1 ]; then
        DEBUG_MSG="<p>Debug: submitted password: $password</p>"
    fi

    user_hash=$(printf '%s' "$password" | sha256sum | awk '{print $1}')

    if [ "$user_hash" = "$HASHED_PASS" ]; then
        destroy_all_sessions
        create_session

        ACTIVE="/login" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<'EOF'
<main>
  <h1>Login successful!</h1>
  <p>Welcome back.</p>
</main>
EOF
        exit 0
    else
        ERROR_MSG='<p>Invalid password.</p>'
    fi
fi

ACTIVE="/login" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<EOF
<main>
  <h1>Login</h1>
  $DEBUG_MSG
  $ERROR_MSG
  <form method="post" action="/cgi-bin/login.sh" autocomplete="off">
    <label for="password">Password</label>
    <input id="password" name="password" type="password" required autofocus />
    <button type="submit">Log in</button>
  </form>
</main>
EOF
