#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_decode.sh
. /var/www/localhost/htdocs/cgi-bin/partials/pagination.sh
. /var/www/localhost/htdocs/cgi-bin/partials/query.sh

DB="${DB:-/var/www/localhost/db/database.db}"
PER_PAGE=20

# Check admin session
if ! validate_session; then
    printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\nAdmin access required.\n"
    exit 0
fi

# Parse page number
PAGE=$(get_query_param "page" "$QUERY_STRING")
case "$PAGE" in
    ''|*[!0-9]*|0) PAGE=1 ;;
esac

total_tags=$(sqlite3 -noheader "$DB" "SELECT COUNT(*) FROM tags;")
total_pages=$(( (total_tags + PER_PAGE - 1) / PER_PAGE ))
[ "$total_pages" -lt 1 ] && total_pages=1

[ "$PAGE" -gt "$total_pages" ] && PAGE="$total_pages"
[ "$PAGE" -lt 1 ] && PAGE=1

OFFSET=$(( (PAGE - 1) * PER_PAGE ))

# Handle POST actions
if [ "$REQUEST_METHOD" = "POST" ]; then
    read -r POST_DATA </dev/stdin
    for pair in $(printf '%s' "$POST_DATA" | tr '&' '\n'); do
        key=${pair%%=*}
        val=${pair#*=}
        dec=$(url_decode "$val")
        case "$key" in
            csrf) CSRF_TOKEN=$(sanitize "$dec") ;;
            action) ACTION=$(sanitize "$dec") ;;
            tag) TAG=$(sanitize_user_input "$dec") ;;
            id) TAG_ID=$(sanitize "$dec") ;;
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

# CSRF token for forms
CSRF_TOKEN=$(generate_csrf_token)

# Fetch tags for current page
TAGS=$(sqlite3 -noheader -separator '|' "$DB" <<SQL
SELECT id, tag FROM tags
ORDER BY tag COLLATE NOCASE ASC
LIMIT $PER_PAGE OFFSET $OFFSET;
SQL
)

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

# Use pagination.sh partial here
render_pagination "/manage" "page" "" "$PAGE" "$total_pages" 10
nav="$PAGINATION_HTML"
[ -n "$nav" ] && nav="<div class=\"pagination\">$nav</div>"

# Output HTML template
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

