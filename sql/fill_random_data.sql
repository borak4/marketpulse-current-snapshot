USE marketpulse;

-- make sure tickers exist
INSERT IGNORE INTO Stock(ticker,name,exchange,sector) VALUES
('AAPL','Apple Inc.','NASDAQ','Tech'),
('MSFT','Microsoft Corp.','NASDAQ','Tech'),
('NVDA','NVIDIA Corp.','NASDAQ','Tech'),
('TSLA','Tesla Inc.','NASDAQ','Auto'),
('AMZN','Amazon.com Inc.','NASDAQ','Consumer'),
('GOOGL','Alphabet Inc.','NASDAQ','Tech'),
('META','Meta Platforms','NASDAQ','Tech'),
('NFLX','Netflix Inc.','NASDAQ','Media'),
('AMD','Advanced Micro Devices','NASDAQ','Tech'),
('INTC','Intel Corp.','NASDAQ','Tech');

-- 1️⃣ PriceBar: 10 tickers × 1000 days = 10k rows
DELETE FROM PriceBar;
INSERT INTO PriceBar(ticker, ts, open, high, low, close, volume)
SELECT s.ticker,
       DATE_ADD('2024-01-01', INTERVAL d.n DAY) + INTERVAL 16 HOUR,
       100 + RAND()*50,
       100 + RAND()*60,
        90 + RAND()*40,
       100 + RAND()*50,
       1000000 + FLOOR(RAND()*200000)
FROM Stock s
JOIN (
  SELECT a.N + b.N*10 + c.N*100 AS n
  FROM (SELECT 0 N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a,
       (SELECT 0 N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) b,
       (SELECT 0 N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) c
) d
WHERE d.n < 1000;

-- 2️⃣ NewsArticle: 3000 fake headlines
DELETE FROM NewsArticle;
INSERT INTO NewsArticle(source_name,title,url,published_at)
SELECT ELT(1+FLOOR(RAND()*3),'Reuters','Bloomberg','WSJ'),
       CONCAT('Headline #', d.n),
       CONCAT('https://news.local/', d.n),
       TIMESTAMP('2025-01-01') + INTERVAL FLOOR(RAND()*120) DAY
FROM (
  SELECT a.N + b.N*10 + c.N*100 AS n
  FROM (SELECT 0 N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a,
       (SELECT 0 N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) b,
       (SELECT 0 N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
        UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) c
) d
WHERE d.n <= 3000;

-- 3️⃣ ArticleMention: each article → random ticker
DELETE FROM ArticleMention;
INSERT INTO ArticleMention(article_id,ticker,relevance)
SELECT na.article_id,
       (SELECT ticker FROM Stock ORDER BY RAND() LIMIT 1),
       ROUND(RAND(),3)
FROM NewsArticle na;

-- 4️⃣ HeadlineTag: random tags
DELETE FROM HeadlineTag;
INSERT INTO HeadlineTag(user_id,article_id,ticker,sentiment)
SELECT 1, na.article_id,
       (SELECT ticker FROM Stock ORDER BY RAND() LIMIT 1),
       ELT(FLOOR(1+RAND()*4),'Bullish','Bearish','Important','Ignore')
FROM NewsArticle na
LIMIT 3000;

-- 5️⃣ StockAnnotation
DELETE FROM StockAnnotation;
INSERT INTO StockAnnotation(user_id,ticker,sentiment,note)
SELECT 1,t.ticker,
       ELT(FLOOR(1+RAND()*3),'Bullish','Bearish','Neutral'),
       CONCAT('Annotation about ',t.ticker)
FROM Stock t;

-- 6️⃣ WatchlistEntry
DELETE FROM WatchlistEntry;
INSERT INTO WatchlistEntry(user_id,ticker)
SELECT 1,ticker FROM Stock LIMIT 5;
