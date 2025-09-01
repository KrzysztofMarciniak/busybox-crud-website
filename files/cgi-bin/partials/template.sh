#!/bin/sh
# BusyBox-compatible template.sh — safe sed escaping

HEADER="/var/www/localhost/htdocs/cgi-bin/partials/header.html"
NAV="/var/www/localhost/htdocs/cgi-bin/partials/nav.html"
FOOTER="/var/www/localhost/htdocs/cgi-bin/partials/footer.html"

# Auto-detect ACTIVE from caller filename if not provided
if [ -z "$ACTIVE" ]; then
  SCRIPT="$(basename "$0" .sh)"
  case "$SCRIPT" in
    index) ACTIVE="/" ;;
    *) ACTIVE="/$SCRIPT" ;;
  esac
fi

# Defaults
TITLE="${TITLE:-My Site}"

# Escape function: escape / and & for sed
escape_for_sed() {
  # printf used to preserve the exact value
  printf '%s' "$1" | sed 's/[\/&]/\\&/g'
}

ESC_TITLE=$(escape_for_sed "$TITLE")
ESC_ACTIVE=$(escape_for_sed "$ACTIVE")

replace_vars() {
  sed -e "s/__TITLE__/${ESC_TITLE}/g" \
      -e "s/__ACTIVE__/${ESC_ACTIVE}/g"
}

# cat parts and apply replacements. main content is stdin.
cat "${HEADER}" | replace_vars
cat "${NAV}"    | replace_vars
cat -           | replace_vars
cat "${FOOTER}" | replace_vars

