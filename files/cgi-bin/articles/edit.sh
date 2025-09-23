#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/sanitize.sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/partials/csrf.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_decode.sh
. /var/www/localhost/htdocs/cgi-bin/partials/query.sh
. /var/www/localhost/htdocs/cgi-bin/redirect.sh
. /var/www/localhost/htdocs/cgi-bin/partials/tags_for_article.sh

ADMIN=0
if validate_session; then ADMIN=1; fi
if [ "$ADMIN" -ne 1 ]; then
    redirect "/404"
    exit 0
fi

DB="${DB:-/var/www/localhost/db/database.db}"

if [ "$REQUEST_METHOD" = "GET" ]; then
    ARTICLE_ID=$(get_query_param "id" "$QUERY_STRING")
    case "$ARTICLE_ID" in
        ''|*[!0-9]*)
            redirect "/404"
            exit 1
            ;;
    esac

    ARTICLE=$(sqlite3 "$DB" "
        SELECT title, content, licence, IFNULL(GROUP_CONCAT(tag_id, ','), '')
        FROM articles
        LEFT JOIN article_tags ON articles.id = article_tags.article_id
        WHERE articles.id = '$ARTICLE_ID'
        GROUP BY articles.id;
    ")

    if [ -z "$ARTICLE" ]; then
        redirect "/404"
        exit 1
    fi

    TITLE=$(sanitize_user_input "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $1}')")
    CONTENT=$(sanitize_user_input "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $2}')")
    LICENCE=$(sanitize_user_input "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $3}')")
    TAG_IDS=$(sanitize "$(printf '%s' "$ARTICLE" | awk -F'|' '{print $4}')")

    TAG_OPTIONS=$(sqlite3 "$DB" "SELECT id, tag FROM tags ORDER BY tag ASC;" |
        while IFS='|' read -r t_id t_name; do
            t_id_s=$(sanitize "$t_id")
            t_name_s=$(sanitize "$t_name")
            case ",$TAG_IDS," in
                *",$t_id_s,"*) selected=" selected" ;;
                *) selected="" ;;
            esac
            printf '<option value="%s"%s>%s</option>\n' "$t_id_s" "$selected" "$t_name_s"
        done)

    CSRF_TOKEN=$(generate_csrf_token)

    ACTIVE="/edit" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<HTML
Content-Type: text/html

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

if [ "$REQUEST_METHOD" = "POST" ]; then
    read -r POST_DATA </dev/stdin

    CSRF_TOKEN=""
    ARTICLE_ID=""
    TITLE=""
    LICENCE=""
    CONTENT=""
    TAGS_RAW=""

    IFS='&'
    for pair in $POST_DATA; do
        key=$(printf '%s' "$pair" | cut -d= -f1)
        val=$(printf '%s' "$pair" | cut -d= -f2-)
        val=$(url_decode "$val")

        case "$key" in
            csrf) CSRF_TOKEN=$(sanitize "$val") ;;
            id) ARTICLE_ID=$(sanitize "$val") ;;
            title) TITLE=$(sanitize_user_input "$val") ;;
            licence) LICENCE=$(sanitize_user_input "$val") ;;
            content) CONTENT=$(sanitize_user_input "$val") ;;
            tags) TAGS_RAW="${TAGS_RAW:+$TAGS_RAW }$(sanitize "$val")" ;;
        esac
    done
    unset IFS

    if ! validate_csrf_token "$CSRF_TOKEN"; then
        redirect "/404"
        exit 0
    fi

    if [ -z "$ARTICLE_ID" ] || [ -z "$TITLE" ] || [ -z "$CONTENT" ]; then
        redirect "/404"
        exit 0
    fi

    sqlite3 "$DB" "
        UPDATE articles
        SET title = '$(sanitize_user_input "$TITLE")',
            content = '$(sanitize_user_input "$CONTENT")',
            licence = '$(sanitize_user_input "$LICENCE")'
        WHERE id = '$ARTICLE_ID';
    "

    sqlite3 "$DB" "DELETE FROM article_tags WHERE article_id = '$ARTICLE_ID';"

    for tag_id in $TAGS_RAW; do
        [ -z "$tag_id" ] && continue
        sqlite3 "$DB" "
        INSERT INTO article_tags (article_id, tag_id)
        VALUES ('$ARTICLE_ID', '$tag_id');
        "
    done

    redirect "/article?id=$ARTICLE_ID"
    exit 0
fi

