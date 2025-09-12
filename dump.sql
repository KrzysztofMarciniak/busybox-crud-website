PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE articles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    date TEXT NOT NULL
);
INSERT INTO articles VALUES(1,'Hello World','This is a sample article.','2025-09-11');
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
    id TEXT PRIMARY KEY,         -- random session ID
    created_at TEXT NOT NULL,    -- timestamp
    expires_at TEXT NOT NULL    -- timestamp
);
INSERT INTO sessions VALUES('da02873b35e864ce2d05a3f94593ec0ced392c17170717dc','1757714444','1757718044');
INSERT INTO sqlite_sequence VALUES('articles',1);
INSERT INTO sqlite_sequence VALUES('tags',2);
COMMIT;
