#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_decode.sh

# ----- admin check ----------------------------------------------------
ADMIN=0
if validate_session; then ADMIN=1; fi
if [ "$ADMIN" -ne 1 ]; then
    printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\nAdmin access required.\n"
    exit 0
fi

# ----- GET: show form -------------------------------------------------
if [ "$REQUEST_METHOD" = "GET" ]; then
    CSRF_TOKEN=$(generate_csrf_token)

    TAG_OPTIONS=$(sqlite3 "$DB" "SELECT id, tag FROM tags ORDER BY tag ASC;" |
        while IFS='|' read -r t_id t_name; do
            printf '<option value="%s">%s</option>\n' "$(sanitize "$t_id")" "$(sanitize "$t_name")"
        done)

    ACTIVE="/add" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<form method="post" action="/add">
  <input type="hidden" name="csrf" value="$CSRF_TOKEN" />
  <label>Title<br><input type="text" name="title" required></label><br><br>
  <label>Licence<br><input type="text" name="licence"></label><br><br>
  <label>Content<br><textarea name="content" rows="10" cols="60" required></textarea></label><br><br>

  <label>Tags (Ctrl‑click for multiple)<br>
    <select name="tags" multiple size="6">
      $TAG_OPTIONS
    </select>
  </label><br><br>

  <button type="submit">Add article</button>
</form>
HTML
    exit 0
fi

# ----- POST: process submission ---------------------------------------
read -r POST_DATA </dev/stdin
for pair in $(printf '%s' "$POST_DATA" | tr '&' '\n'); do
    key=${pair%%=*}
    val=${pair#*=}
    case "$key" in
        csrf)
            CSRF_TOKEN=$(sanitize "$val") ;;  
        title)
            dec=$(url_decode "$val")
            TITLE=$(sanitize_user_input "$dec") ;;
        licence)
            dec=$(url_decode "$val")
            LICENCE=$(sanitize_user_input "$dec") ;;
        content)
            dec=$(url_decode "$val")
            CONTENT=$(sanitize_user_input "$dec") ;;
        tags)
            dec=$(url_decode "$val")
            TAGS_RAW=$(printf '%s' "$dec") ;;
    esac
done

if ! validate_csrf_token "$CSRF_TOKEN"; then
    printf "Status: 403 Forbidden\r\nContent-Type: text/plain\r\n\r\nInvalid CSRF token.\n"
    exit 0
fi

[ -z "$TITLE" ] || [ -z "$CONTENT" ] && {
    printf "Status: 400 Bad Request\r\nContent-Type: text/plain\r\n\r\nTitle and content required.\n"
    exit 0
}

TODAY=$(date +%F)
ARTICLE_ID=$(sqlite3 "$DB" "
INSERT INTO articles (title, content, date, licence)
VALUES ('$(sanitize_user_input "$TITLE")', '$(sanitize_user_input "$CONTENT")', '$TODAY', '$(sanitize_user_input "$LICENCE")');
SELECT last_insert_rowid();
")

# ----- handle tags (no `read`) -----------------------------------------
TAG_IDS=$(printf '%s' "$TAGS_RAW" | tr '&' ' ')
for tag_id in $TAG_IDS; do
    tag_id=$(sanitize "$tag_id")
    [ -z "$tag_id" ] && continue
    sqlite3 "$DB" "
    INSERT OR IGNORE INTO article_tags (article_id, tag_id)
    VALUES ('$ARTICLE_ID', '$tag_id');
    "
done

printf "Status: 303 See Other\r\nLocation: /article?id=$ARTICLE_ID\r\n\r\n"
