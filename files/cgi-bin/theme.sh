#!/bin/sh
# toggle dark/light theme and redirect back

THEME="dark"
[ -n "$HTTP_COOKIE" ] && echo "$HTTP_COOKIE" | grep -q 'theme=dark' && THEME="light"
[ -n "$HTTP_COOKIE" ] && echo "$HTTP_COOKIE" | grep -q 'theme=light' && THEME="dark"

# Send headers including redirect
echo "Content-type: text/html"
echo "Set-Cookie: theme=$THEME; Path=/; Max-Age=31536000"
echo "Location: /"
echo

