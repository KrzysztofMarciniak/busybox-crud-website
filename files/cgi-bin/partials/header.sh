#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh

THEME="dark"
if [ -n "$HTTP_COOKIE" ]; then
    echo "$HTTP_COOKIE" | grep -q 'theme=light' && THEME="light"
fi

echo "Content-type: text/html"
echo "Cache-Control: max-age=300"
echo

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

