#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh  # make sure this defines validate_session

PASS_FILE=/var/www/localhost/htdocs/cgi-bin/password.sh
if [ -f "$PASS_FILE" ]; then
    . "$PASS_FILE"
else
    NO_PASS=1
fi

THEME=dark
if [ -n "$HTTP_COOKIE" ] && echo "$HTTP_COOKIE" | grep -q 'theme=light'; then
    THEME=light
fi

if [ "${NO_PASS:-0}" -eq 1 ]; then
    WARN='<p"><strong>No password set!</strong></p>
<p>Run <code>./create_password.sh</code> in the projects repo and restart the server.</p>'
else
    WARN=''
fi

# Check session
ADMIN_TEXT=""
if validate_session; then
    ADMIN_TEXT='<p><small>Logged in as admin</small></p>'
fi

cat <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$PAGE_TITLE</title>
  <link rel="stylesheet" href="/css/style.css">
  <link rel="icon" href="data:,">
</head>
<body class="$THEME">
  <header role="banner" aria-label="Main Header" aria-describedby="site-motto">
    <h1>$PAGE_TITLE</h1>
    $WARN
    $ADMIN_TEXT
    <p id="site-motto">
      <small>"for those who value efficiency"</small>
    </p>
  </header>
HTML
