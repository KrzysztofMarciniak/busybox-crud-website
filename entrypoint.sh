#!/bin/sh
set -e

# Database directory and file
DB_DIR="/var/www/localhost/db"
DB="$DB_DIR/database.db"

log() {
    echo "[ENTRYPOINT] $(date '+%Y-%m-%d %H:%M:%S') - $*"
}

# Ensure the database directory exists
if [ ! -d "$DB_DIR" ]; then
    log "Creating database directory..."
    mkdir -p "$DB_DIR"
fi

# Ensure database file exists
if [ ! -f "$DB" ]; then
    log "Database does not exist, creating..."
    touch "$DB"
fi

# Fix ownership and permissions
log "Setting database ownership and permissions..."
chown lighttpd:lighttpd "$DB"
chmod 0600 "$DB"

# Optional: fix parent dir permissions so lighttpd can write
chown lighttpd:lighttpd "$DB_DIR"
chmod 0700 "$DB_DIR"

# Setup iptables
log "Setting up iptables rules..."
iptables -F
iptables -A INPUT -p tcp --syn --dport 80 -m connlimit --connlimit-above 10 --connlimit-mask 32 -j REJECT
iptables -A INPUT -p tcp ! --syn -m state --state NEW -j DROP
iptables -A INPUT -p tcp --tcp-flags ALL ALL -j DROP
iptables -A INPUT -p tcp --tcp-flags ALL NONE -j DROP
iptables -A INPUT -p icmp --icmp-type echo-request -m limit --limit 1/sec -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
iptables -A INPUT -p tcp --dport 80 -m state --state NEW -m hashlimit --hashlimit-name http --hashlimit-above 30/min --hashlimit-mode srcip --hashlimit-burst 10 -j DROP

# Start Lighttpd
log "Starting Lighttpd..."
exec lighttpd -D -f /etc/lighttpd/lighttpd.conf
