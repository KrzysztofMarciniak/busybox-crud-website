#!/bin/sh

. /var/www/localhost/htdocs/cgi-bin/partials/url_encode.sh


# render_pagination args:
#   1 = base_path (e.g., /tag or /tags)
#   2 = query_param_name (e.g., search) - optional
#   3 = query_param_value (raw, will be URL-encoded) - optional
#   4 = page (current page, number)
#   5 = total_pages (number)
#   6 = per_block (optional, default 10 - how many page links to show)
# Outputs HTML string in variable PAGINATION_HTML
render_pagination() {
    local base_path="$1" qname="$2" qval="$3" page="$4" total_pages="$5" per_block="${6:-10}"
    [ -z "$base_path" ] && return 1

    case "$page" in ''|*[!0-9]*) page=1 ;; esac
    case "$total_pages" in ''|*[!0-9]*) total_pages=1 ;; esac
    [ "$total_pages" -lt 1 ] && total_pages=1
    [ "$page" -gt "$total_pages" ] && page="$total_pages"

    local qenc query=""
    if [ -n "$qname" ] && [ -n "$qval" ]; then
        qenc=$(url_encode "$qval")
        query="${qname}=${qenc}&"
    fi

    local nav_parts=""
    if [ "$page" -gt 1 ]; then
        nav_parts="${nav_parts}<a href=\"${base_path}?${query}page=1\">&laquo; First</a> | "
        local prev=$((page - 1))
        nav_parts="${nav_parts}<a href=\"${base_path}?${query}page=${prev}\">&lsaquo; Previous</a>"
    fi

    local show_pages="$per_block"
    local start_page=$((page - show_pages/2))
    [ "$start_page" -lt 1 ] && start_page=1
    local end_page=$((start_page + show_pages - 1))
    [ "$end_page" -gt "$total_pages" ] && end_page=$total_pages
    start_page=$(( end_page - show_pages + 1 ))
    [ "$start_page" -lt 1 ] && start_page=1

    if [ "$start_page" -lt "$page" ] && [ "$total_pages" -gt 1 ]; then
        nav_parts="${nav_parts} | "
    fi

    local p
    for p in $(seq "$start_page" "$end_page"); do
        if [ "$p" -eq "$page" ]; then
            nav_parts="${nav_parts}<span class=\"active-page\">$p</span>"
        else
            nav_parts="${nav_parts}<a href=\"${base_path}?${query}page=${p}\">$p</a>"
        fi
        [ "$p" -lt "$end_page" ] && nav_parts="${nav_parts} "
    done

    if [ "$page" -lt "$total_pages" ]; then
        nav_parts="${nav_parts} | "
        local next=$((page + 1))
        nav_parts="${nav_parts}<a href=\"${base_path}?${query}page=${next}\">Next &rsaquo;</a> | "
        nav_parts="${nav_parts}<a href=\"${base_path}?${query}page=${total_pages}\">Last &raquo;</a>"
    fi

    if [ -n "$nav_parts" ]; then
        PAGINATION_HTML="<div class=\"pagination\">${nav_parts}</div>"
    else
        PAGINATION_HTML=""
    fi

    return 0
}
