#!/bin/sh

url_decode() {
  local data="${1//+/ }"
  printf '%b' "${data//%/\\x}"
}
