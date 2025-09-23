#!/bin/sh

html_escape() {
  printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' \
                        -e 's/"/\&quot;/g' -e "s/'/&#39;/g"
}
