#!/bin/sh
# toggle dark/light theme and redirect back

case "$HTTP_COOKIE" in
  *theme=dark*)  THEME="light" ;;
  *theme=light*) THEME="dark" ;;
  *)            THEME="dark" ;; 
esac


# Send headers including redirect
echo "Set-Cookie: theme=$THEME; Path=/; Max-Age=31536000"
echo "Location: /"
echo
