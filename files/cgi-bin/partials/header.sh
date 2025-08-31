#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh

THEME="dark"
if [ -n "$HTTP_COOKIE" ]; then
    echo "$HTTP_COOKIE" | grep -q 'theme=light' && THEME="light"
fi

cat <<HTML
<!DOCTYPE html>
<html>
<head>
  <title>$PAGE_TITLE</title>
  <link rel="stylesheet" href="/css/style.css">
</head>
<body class="$THEME">
  <header>
    <h1>Welcome to My Minimal Site</h1>
  </header>
HTML
