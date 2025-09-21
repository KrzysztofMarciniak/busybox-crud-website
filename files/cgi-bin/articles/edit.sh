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

# ----- GET: show edit form --------------------------------------------
if [ "$REQUEST_METHOD" = "GET" ]; then
    # Sanitize QUERY_STRING and extract the id parameter
    QUERY_STRING=$(sanitize "${QUERY_STRING:-}")
    ARTICLE_ID=$(echo "$QUERY_STRING" | sed -n 's/.*id=\([0-9][0-9]*\).*/\1/p')

    # Validate ARTICLE_ID
    case "$ARTICLE_ID" in
        ''|*[!0-9]*)
            printf "Status: 404 Not Found\r\nContent-Type: text/plain\r\n\r\nArticle not found.\n"
            exit 1
            ;;
    esac

    # Fetch article details
    ARTICLE=$(sqlite3 "$DB" "
    SELECT title, content, licence, IFNULL(GROUP_CONCAT(tag_id, ','), '')
    FROM articles
    LEFT JOIN article_tags ON articles.id = article_tags.article_id
    WHERE articles.id = '$ARTICLE_ID'
    GROUP BY articles.id;
    ")

    if [ -z "$ARTICLE" ]; then
        printf "Status: 404 Not Found\r\nContent-Type: text/plain\r\n\r\nArticle not found.\n"
        exit 1
    fi

    TITLE=$(sanitize_user_input "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $1}')")
    CONTENT=$(sanitize_user_input "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $2}')")
    LICENCE=$(sanitize_user_input "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $3}')")
    TAG_IDS=$(sanitize "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $4}')")

    # Generate tag options with pre-selected tags
    TAG_OPTIONS=$(sqlite3 "$DB" "SELECT id, tag FROM tags ORDER BY tag ASC;" |
        while IFS='|' read -r t_id t_name; do
            t_id_sanitized=$(sanitize "$t_id")
            t_name_sanitized=$(sanitize "$t_name")
            if printf '%s' "$TAG_IDS" | grep -q "\b$t_id_sanitized\b"; then
                printf '<option value="%s" selected>%s</option>\n' "$t_id_sanitized" "$t_name_sanitized"
            else
                printf '<option value="%s">%s</option>\n' "$t_id_sanitized" "$t_name_sanitized"
            fi
        done)

    CSRF_TOKEN=$(generate_csrf_token)

    ACTIVE="/edit" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
<form method="post" action="/edit">
  <input type="hidden" name="csrf" value="$CSRF_TOKEN" />
  <input type="hidden" name="id" value="$ARTICLE_ID" />
  <label>Title<br><input type="text" name="title" value="$TITLE" required></label><br><br>
  <label>Licence<br><input type="text" name="licence" value="$LICENCE"></label><br><br>
  <label>Content<br><textarea name="content" rows="10" cols="60" required>$CONTENT</textarea></label><br><br>

  <label>Tags (Ctrl‑click for multiple)<br>
    <select name="tags" multiple size="6">
      $TAG_OPTIONS
    </select>
  </label><br><br>

  <button type="submit">Save Changes</button>
</form>
HTML
    exit 0
fi

# ----- POST: process submission ---------------------------------------
if [ "$REQUEST_METHOD" = "POST" ]; then
    read -r POST_DATA </dev/stdin
for pair in $(printf '%s' "$POST_DATA" | tr '&' '\n'); do
    key=${pair%%=*}
    val=${pair#*=}
    case "$key" in
        csrf)
            CSRF_TOKEN=$(sanitize "$val") ;;
        id)
            ARTICLE_ID=$(sanitize "$val") ;;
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

    if [ -z "$ARTICLE_ID" ] || [ -z "$TITLE" ] || [ -z "$CONTENT" ]; then
        printf "Status: 400 Bad Request\r\nContent-Type: text/plain\r\n\r\nArticle ID, title, and content are required.\n"
        exit 0
    fi

    # Update the article
    sqlite3 "$DB" "
    UPDATE articles
    SET title = '$(sanitize_user_input "$TITLE")', content = '$(sanitize_user_input "$CONTENT")', licence = '$(sanitize_user_input "$LICENCE")'
    WHERE id = '$ARTICLE_ID';
    "

    # Clear existing tags and insert new ones
    sqlite3 "$DB" "DELETE FROM article_tags WHERE article_id = '$ARTICLE_ID';"
    TAG_IDS=$(printf '%s' "$TAGS_RAW" | tr '&' ' ')
    for tag_id in $TAG_IDS; do
        tag_id=$(sanitize "$tag_id")
        [ -z "$tag_id" ] && continue
        sqlite3 "$DB" "
        INSERT INTO article_tags (article_id, tag_id)
        VALUES ('$ARTICLE_ID', '$tag_id');
        "
    done

    printf "Status: 303 See Other\r\nLocation: /article?id=$ARTICLE_ID\r\n\r\n"
    exit 0
fi
