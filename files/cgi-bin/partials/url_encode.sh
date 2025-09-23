#!/bin/sh

url_encode() {
  printf '%s' "$1" | sed -e 's/ /+/g' -e 's/"/%22/g' -e "s/'/%27/g" -e 's/&/%26/g'
}
