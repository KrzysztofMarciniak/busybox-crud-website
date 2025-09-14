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
    date TEXT NOT NULL
);
INSERT INTO articles VALUES(1,'Hello World','Lorem ipsum dolor sit amet, consectetur adipiscing elit.Vivamus lacinia odio vitae vestibulum vestibulum.Cras venenatis euismod malesuada.Integer non libero at sapien facilisis tincidunt.Curabitur sit amet urna vitae neque facilisis bibendum.Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas.Vestibulum tortor quam, feugiat vitae, ultricies eget, tempor sit amet, ante.Donec eu libero sit amet quam egestas semper.Aenean ultricies mi vitae est.Mauris placerat eleifend leo.Quisque sit amet est et sapien ullamcorper pharetra.Vestibulum erat wisi, condimentum sed, commodo vitae, ornare sit amet, wisi.Nam dui mi, tincidunt quis, accumsan porttitor, facilisis luctus, metus.Phasellus ultrices nulla quis nibh.Quisque a lectus.Donec consectetuer ligula vulputate sem tristique cursus.Nullam dictum felis eu pede mollis pretium.Integer tincidunt.Cras dapibus.Vivamus elementum semper nisi.Aenean vulputate eleifend tellus.Aenean leo ligula, porttitor eu, consequat vitae, eleifend ac, enim.Aliquam lorem ante, dapibus in, viverra quis, feugiat a, tellus.Phasellus viverra nulla ut metus varius laoreet.Curabitur ullamcorper ultricies nisi.Nam eget dui.Etiam rhoncus.Maecenas tempus, tellus eget condimentum rhoncus, sem quam semper libero, sit amet adipiscing sem neque sed ipsum.Proin quam.Etiam ultrices.Suspendisse in justo eu magna luctus suscipit.Sed lectus.Integer euismod lacus luctus magna.Mauris ipsum.Nulla metus metus, ullamcorper vel, tincidunt sed, euismod in, nibh.Quisque volutpat condimentum velit.Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos.','2025-09-11');
INSERT INTO articles VALUES(2,'Second Post','Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.','2025-09-12');
INSERT INTO articles VALUES(3,'Third Post','Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.','2025-09-13');
INSERT INTO articles VALUES(4,'Fourth Post','Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.','2025-09-14');
INSERT INTO articles VALUES(5,'Fifth Post','Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.','2025-09-15');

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
