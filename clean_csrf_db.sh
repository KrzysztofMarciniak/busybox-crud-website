#!/bin/sh
set -e

CSRF_DB="/var/www/localhost/db/csrf.db"
LOCK="/var/lock/clean_csrf_db.lock"

# optional flock if available
if command -v flock >/dev/null 2>&1; then
  exec 9>"$LOCK"
  flock -n 9 || exit 0
fi

[ -f "$CSRF_DB" ] || exit 0

TABLE=$(sqlite3 "$CSRF_DB" "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND (name IN ('csrf_tokens','csrf','tokens','csrf_table') OR name LIKE '%csrf%' OR name LIKE '%token%') LIMIT 1;")
if [ -z "$TABLE" ]; then
  TABLE=$(sqlite3 "$CSRF_DB" "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' LIMIT 1;")
fi
[ -n "$TABLE" ] || exit 0

sqlite3 "$CSRF_DB" "DELETE FROM \"$TABLE\" WHERE rowid NOT IN (SELECT rowid FROM \"$TABLE\" ORDER BY rowid DESC LIMIT 1);"
