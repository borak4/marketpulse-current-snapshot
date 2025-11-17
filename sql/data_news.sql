USE marketpulse;

-- Allow larger recursive loaders if you ever need them
-- SET SESSION cte_max_recursion_depth = 10000;

-- Staging table just for this load (drops with the session)
CREATE TEMPORARY TABLE tmp_news (
  source_name  VARCHAR(255),
  title        VARCHAR(512),
  url          VARCHAR(1024),
  published_at DATETIME
);

LOAD DATA LOCAL INFILE 'C:/ABSOLUTE/PATH/news.csv'
INTO TABLE tmp_news
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(source_name, title, url, published_at);

-- Upsert into main table using URL as natural key
INSERT INTO NewsArticle (source_name, title, url, published_at)
SELECT source_name, title, url, published_at
FROM tmp_news
ON DUPLICATE KEY UPDATE
  source_name=VALUES(source_name),
  title=VALUES(title),
  published_at=VALUES(published_at);
