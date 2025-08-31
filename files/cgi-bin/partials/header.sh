#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh

THEME="dark"
if [ -n "$HTTP_COOKIE" ]; then
    echo "$HTTP_COOKIE" | grep -q 'theme=light' && THEME="light"
fi

echo "Content-Type: text/html"
echo "Cache-Control: max-age=3600" # 1 h user cache.
echo

cat <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$PAGE_TITLE</title>
  <link rel="stylesheet" href="/css/style.css">
</head>
<body class="$THEME">
  <header role="banner" aria-label="Main Header" aria-describedby="site-motto">
  <h1>$PAGE_TITLE</h1>
  <p id="site-motto" style="text-align:center; font-size: 80%;">
    <small>"for those who value efficiency"</small>
  </p>
</header>
HTML

