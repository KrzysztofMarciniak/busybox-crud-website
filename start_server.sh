#!/bin/sh
set -e

IMAGE_NAME="website"
CONTAINER_NAME="mysite"
HOST_PORT=80
CONTAINER_PORT=80
HOST_DB_PATH="./database.db"

# Create database if missing and seed with schema/data
if [ ! -f "$HOST_DB_PATH" ]; then
    echo "Creating new SQLite database and seeding..."
    sqlite3 "$HOST_DB_PATH" <<'EOF'
PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE articles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    date TEXT NOT NULL
);
INSERT INTO articles VALUES(1,'Hello World','This is a sample article.','2025-09-11');
INSERT INTO articles VALUES(2,'Second Post','Content for article 2.','2025-09-12');
INSERT INTO articles VALUES(3,'Third Post','Content for article 3.','2025-09-13');
INSERT INTO articles VALUES(4,'Fourth Post','Content for article 4.','2025-09-14');
INSERT INTO articles VALUES(5,'Fifth Post','Content for article 5.','2025-09-15');
INSERT INTO articles VALUES(6,'Sixth Post','Content for article 6.','2025-09-16');
INSERT INTO articles VALUES(7,'Seventh Post','Content for article 7.','2025-09-17');
INSERT INTO articles VALUES(8,'Eighth Post','Content for article 8.','2025-09-18');
INSERT INTO articles VALUES(9,'Ninth Post','Content for article 9.','2025-09-19');
INSERT INTO articles VALUES(10,'Tenth Post','Content for article 10.','2025-09-20');
INSERT INTO articles VALUES(11,'Eleventh Post','Content for article 11.','2025-09-21');
INSERT INTO articles VALUES(12,'Twelfth Post','Content for article 12.','2025-09-22');
INSERT INTO articles VALUES(13,'Thirteenth Post','Content for article 13.','2025-09-23');
INSERT INTO articles VALUES(14,'Fourteenth Post','Content for article 14.','2025-09-24');
INSERT INTO articles VALUES(15,'Fifteenth Post','Content for article 15.','2025-09-25');
INSERT INTO articles VALUES(16,'Sixteenth Post','Content for article 16.','2025-09-26');
INSERT INTO articles VALUES(17,'Seventeenth Post','Content for article 17.','2025-09-27');
INSERT INTO articles VALUES(18,'Eighteenth Post','Content for article 18.','2025-09-28');
INSERT INTO articles VALUES(19,'Nineteenth Post','Content for article 19.','2025-09-29');
INSERT INTO articles VALUES(20,'Twentieth Post','Content for article 20.','2025-09-30');
INSERT INTO articles VALUES(21,'Twenty-First Post','Content for article 21.','2025-10-01');

CREATE TABLE tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tag TEXT UNIQUE NOT NULL
);
INSERT INTO tags VALUES(1,'tech');
INSERT INTO tags VALUES(2,'linux');
CREATE TABLE article_tags (
    article_id INTEGER NOT NULL,
    tag_id INTEGER NOT NULL,
    PRIMARY KEY (article_id, tag_id),
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);
INSERT INTO article_tags VALUES(1,1);
INSERT INTO article_tags VALUES(1,2);
CREATE TABLE sessions (
    id TEXT PRIMARY KEY,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);
INSERT INTO sqlite_sequence VALUES('articles',1);
INSERT INTO sqlite_sequence VALUES('tags',2);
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
