#!/bin/sh

case "$HTTP_COOKIE" in
  *theme=dark*)  THEME="light" ;;
  *theme=light*) THEME="dark" ;;
  *)            THEME="dark" ;; 
esac

echo "Set-Cookie: theme=$THEME; Path=/; Max-Age=31536000"
echo "Location: /"
echo
