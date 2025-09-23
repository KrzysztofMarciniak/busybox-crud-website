#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/html_escape.sh
. /var/www/localhost/htdocs/cgi-bin/partials/url_encode.sh

get_article_tags() {
    local article_id="$1"
    [ -z "$article_id" ] && return 1
    sqlite3 -noheader -separator '|' "$DB" "
    SELECT t.id, t.tag
    FROM tags t
    JOIN article_tags at ON t.id = at.tag_id
    WHERE at.article_id = $(printf '%d' "$article_id")
    ORDER BY t.tag COLLATE NOCASE;"
}

render_article_tags() {
    local article_id="$1"
    local template="${2:-/tag?search=%s}"
    local id tag first=1
    local out=""
    while IFS='|' read -r id tag; do
        [ -z "$id" ] && continue
        tag=$(html_escape "$tag")
        if [ "$first" -eq 1 ]; then
            first=0
        else
            out="${out} "
        fi
        if printf '%s' "$template" | grep -q '%d'; then
            url=$(printf "$template" "$id")
        else
            url=$(printf "$template" "$(url_encode "$tag")")
        fi
        out="${out}<a href=\"${url}\" class=\"tag\">${tag}</a>"
    done <<EOF
$(get_article_tags "$article_id")
EOF
    [ -n "$out" ] && printf '<small class="tags">%s</small>' "$out"
}
