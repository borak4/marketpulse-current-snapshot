USE marketpulse;


-- Q1: Top movers (no strict-mode warning)
SELECT s.ticker,
       ROUND((MAX(pb.close) - MIN(pb.close)) / MIN(pb.close) * 100, 2) AS pct_move,
       MAX(n.title) AS example_title,
       MAX(n.url)   AS example_url
FROM Stock s
JOIN PriceBar pb   ON s.ticker = pb.ticker
LEFT JOIN ArticleMention am ON am.ticker = s.ticker
LEFT JOIN NewsArticle n     ON n.article_id = am.article_id
WHERE pb.ts >= CURDATE() - INTERVAL 7 DAY
GROUP BY s.ticker
ORDER BY pct_move DESC
LIMIT 15;


-- Q2: Latest news for a user's watchlist

SELECT w.user_id,
       w.ticker,
       n.title,
       n.published_at,
       n.url
FROM WatchlistEntry w
JOIN ArticleMention am ON am.ticker = w.ticker
JOIN NewsArticle n     ON n.article_id = am.article_id
WHERE w.user_id = 1
  AND n.published_at >= CURDATE() - INTERVAL 7 DAY
ORDER BY n.published_at DESC
LIMIT 15;


-- Q3: Sentiment summary per stock
SELECT ht.ticker,
       SUM(ht.sentiment = 'Bullish')  AS bullish_count,
       SUM(ht.sentiment = 'Bearish')  AS bearish_count,
       SUM(ht.sentiment = 'Important') AS important_count,
       SUM(ht.sentiment = 'Ignore')    AS ignore_count,
       COUNT(*) AS total_tags
FROM HeadlineTag ht
JOIN NewsArticle n ON n.article_id = ht.article_id
GROUP BY ht.ticker
HAVING total_tags >= 10
ORDER BY bullish_count DESC
LIMIT 15;


-- Q4: Articles published before a big (>3%) next-day move
SELECT n.article_id,
       am.ticker,
       n.title,
       n.published_at
FROM NewsArticle n
JOIN ArticleMention am ON am.article_id = n.article_id
WHERE am.ticker IN (
    SELECT p0.ticker
    FROM PriceBar p0
    JOIN PriceBar p1
      ON p0.ticker = p1.ticker
     AND DATE(p1.ts) = DATE(p0.ts) + INTERVAL 1 DAY
    WHERE (p1.close - p0.close) / p0.close * 100 > 3
)
ORDER BY n.published_at DESC
LIMIT 15;
