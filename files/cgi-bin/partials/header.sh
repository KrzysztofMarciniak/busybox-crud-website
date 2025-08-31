#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh

cat <<HTML
Content-type: text/html
Cache-Control: max-age=300

<!DOCTYPE html>
<html>
<head>
  <title>$PAGE_TITLE</title>
  <link rel="stylesheet" href="/css/style.css">
</head>
<body>
  <header>
    <h1>Welcome to My Minimal Site</h1>
  </header>
HTML

