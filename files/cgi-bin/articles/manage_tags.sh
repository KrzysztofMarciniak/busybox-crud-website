#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_decode.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=20
SEP=$'\x1F'

# Check admin session
if ! validate_session; then
    printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\nAdmin access required.\n"
    exit 0
fi

# Parse page number
PAGE=1
for kv in $(printf '%s' "${QUERY_STRING:-}" | tr '&' ' '); do
    case "$kv" in
        page=*) v=${kv#page=} ; PAGE=$(sanitize "$v") ;;
    esac
done
case "$PAGE" in ''|*[!0-9]*|0) PAGE=1 ;; esac
OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# Handle tag actions (POST)
if [ "$REQUEST_METHOD" = "POST" ]; then
    read -r POST_DATA </dev/stdin
    for pair in $(printf '%s' "$POST_DATA" | tr '&' '\n'); do
        key=${pair%%=*}
        val=${pair#*=}
        dec=$(url_decode "$val")
        case "$key" in
            csrf)
                CSRF_TOKEN=$(sanitize "$dec") ;;
            action)
                ACTION=$(sanitize "$dec") ;;
            tag)
                TAG=$(sanitize_user_input "$dec") ;;
            id)
                TAG_ID=$(sanitize "$dec") ;;
        esac
    done

    if ! validate_csrf_token "$CSRF_TOKEN"; then
        printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\nInvalid CSRF token.\n"
        exit 0
    fi

    case "$ACTION" in
        create)
            [ -n "$TAG" ] && sqlite3 "$DB" "INSERT OR IGNORE INTO tags (tag) VALUES ('$TAG');"
            ;;
        delete)
            [ -n "$TAG_ID" ] && sqlite3 "$DB" "DELETE FROM tags WHERE id = '$TAG_ID';"
            ;;
        modify)
            [ -n "$TAG_ID" ] && [ -n "$TAG" ] && sqlite3 "$DB" "UPDATE tags SET tag = '$TAG' WHERE id = '$TAG_ID';"
            ;;
    esac

    printf "Status: 303 See Other\r\nLocation: /manage?page=$PAGE\r\n\r\n"
    exit 0
fi

# CSRF token
CSRF_TOKEN=$(generate_csrf_token)

# Get total count and calculate pages
total_tags=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM tags;")
[ -z "$total_tags" ] && total_tags=0
total_pages=$(( (total_tags + PER_PAGE - 1) / PER_PAGE ))

# Retrieve paginated tags
TAGS=$(sqlite3 -noheader -separator '|' "$DB" <<SQL
SELECT id, tag FROM tags
ORDER BY tag COLLATE NOCASE ASC
LIMIT $PER_PAGE OFFSET $OFFSET;
SQL
)

# Generate HTML form rows
rows=""
while IFS='|' read -r ID TAG; do
    [ -z "$ID" ] && continue
    tag_esc=$(sanitize_user_input "$TAG")
    rows="${rows}
    <tr>
      <td>$ID</td>
      <td>
        <form method=\"post\" style=\"display:inline;\">
          <input type=\"hidden\" name=\"csrf\" value=\"$CSRF_TOKEN\">
          <input type=\"hidden\" name=\"action\" value=\"modify\">
          <input type=\"hidden\" name=\"id\" value=\"$ID\">
          <input type=\"text\" name=\"tag\" value=\"$tag_esc\">
          <button type=\"submit\">Update</button>
        </form>
      </td>
      <td>
        <form method=\"post\" style=\"display:inline;\" onsubmit=\"return confirm('Delete tag: $tag_esc?')\">
          <input type=\"hidden\" name=\"csrf\" value=\"$CSRF_TOKEN\">
          <input type=\"hidden\" name=\"action\" value=\"delete\">
          <input type=\"hidden\" name=\"id\" value=\"$ID\">
          <button type=\"submit\">Delete</button>
        </form>
      </td>
    </tr>"
done <<EOF
$TAGS
EOF

# Pagination nav
nav=""
if [ "$PAGE" -gt 1 ]; then
    prev=$((PAGE - 1))
    nav="$nav <a href=\"/manage?page=1\">&laquo; First</a> <a href=\"/manage?page=$prev\">&lsaquo; Prev</a>"
fi

for p in $(seq 1 "$total_pages"); do
    if [ "$p" -eq "$PAGE" ]; then
        nav="$nav <span class=\"active-page\">$p</span>"
    else
        nav="$nav <a href=\"/manage?page=$p\">$p</a>"
    fi
done

if [ "$PAGE" -lt "$total_pages" ]; then
    next=$((PAGE + 1))
    nav="$nav <a href=\"/manage?page=$next\">Next &rsaquo;</a> <a href=\"/manage?page=$total_pages\">Last &raquo;</a>"
fi

[ -n "$nav" ] && nav="<div class=\"pagination\">$nav</div>"

# Output HTML using template
ACTIVE="/manage" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<h2>Manage Tags</h2>

<form method="post" style="margin-bottom: 1.5em;">
  <input type="hidden" name="csrf" value="$CSRF_TOKEN">
  <input type="hidden" name="action" value="create">
  <input type="text" name="tag" placeholder="New tag" required>
  <button type="submit">Add Tag</button>
</form>

<table>
  <thead>
    <tr><th>ID</th><th>Tag</th><th>Actions</th></tr>
  </thead>
  <tbody>
    $rows
  </tbody>
</table>

<br>
$nav
<br><br>
HTML
