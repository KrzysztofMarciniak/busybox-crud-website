#!/bin/sh
set -e

IMAGE_NAME="website"
CONTAINER_NAME="mysite"
HOST_PORT=80
CONTAINER_PORT=80
HOST_DB_PATH="./database.db"

if [ ! -f "$HOST_DB_PATH" ]; then
    echo "Creating new SQLite database and seeding..."
    sqlite3 "$HOST_DB_PATH" <<'EOF'
PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE articles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    date TEXT NOT NULL,
    licence TEXT
);
CREATE TABLE tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tag TEXT UNIQUE NOT NULL
);
CREATE TABLE article_tags (
    article_id INTEGER NOT NULL,
    tag_id INTEGER NOT NULL,
    PRIMARY KEY (article_id, tag_id),
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);
CREATE TABLE sessions (
    id TEXT PRIMARY KEY,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);
COMMIT;
EOF
fi

sudo chmod 644 ./database.db
# Build the Docker image
docker build -t "$IMAGE_NAME" .

# Remove old container if exists
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
    docker rm -f "$CONTAINER_NAME"
fi

# Run container with mounted DB
docker run -d \
    --name "$CONTAINER_NAME" \
    -p "$HOST_PORT:$CONTAINER_PORT" \
    --cap-add NET_ADMIN \
    -v "$HOST_DB_PATH:/var/www/localhost/db/database.db" \
    "$IMAGE_NAME"
