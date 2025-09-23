#!/bin/sh

redirect() {
    printf "Status: 302 Found\r\n"
    printf "Location: %s\r\n\r\n" "$1"
    exit 0
}
