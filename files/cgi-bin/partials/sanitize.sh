#!/bin/sh
sanitize() {
    input="$1"
    input=$(printf '%s' "$input" | tr -d '\000')
    input=$(printf '%s' "$input" | tr -d '\r\n')
    input=$(printf '%s' "$input" | tr -cd '\40-\176')
    input=$(printf '%s' "$input" | sed -e 's/[`$()|&;<>\\]//g')
    input=$(printf '%s' "$input" | sed -e 's/^[ \t]*//' -e 's/[ \t]*$//')
    input=$(printf '%s' "$input" | sed -e 's/  \+/ /g')
    input=$(printf '%s' "$input" | sed \
        -e 's/&/\&amp;/g' \
        -e 's/</\&lt;/g' \
        -e 's/>/\&gt;/g' \
        -e 's/"/\&quot;/g' \
        -e "s/'/&#39;/g")
    printf '%s' "$input"
}
sanitize_user_input() {
    input="$1"
    input=$(printf '%s' "$input" | tr -d '\000')
    input=$(printf '%s' "$input" | tr -cd '\0-\177') 
    input=$(printf '%s' "$input" | sed -e 's/[`$()|&;<>\\]//g') 
    input=$(printf '%s' "$input" | sed \
        -e 's/&/\&amp;/g' \
        -e 's/</\&lt;/g' \
        -e 's/>/\&gt;/g' \
        -e 's/"/\&quot;/g' \
        -e "s/'/&#39;/g") 
    printf '%s' "$input"
}
