USE marketpulse;

-- One mention per article (you can run this twice to increase density)
INSERT INTO ArticleMention(article_id, ticker, relevance)
SELECT na.article_id,
       (SELECT ticker FROM Stock ORDER BY RAND() LIMIT 1),
       ROUND(RAND(),3)
FROM NewsArticle na;

-- 3000 tags from users on articles (for various tickers)
INSERT INTO HeadlineTag(user_id, article_id, ticker, sentiment, note)
SELECT
  (SELECT user_id FROM User ORDER BY RAND() LIMIT 1),
  na.article_id,
  (SELECT ticker FROM Stock ORDER BY RAND() LIMIT 1),
  ELT(FLOOR(1+RAND()*4),'Bullish','Bearish','Important','Ignore'),
  NULL
FROM NewsArticle na
ORDER BY RAND()
LIMIT 3000;

-- Optional: small batch of historical stock annotations
INSERT INTO StockAnnotation(user_id, ticker, sentiment, note)
SELECT u.user_id, s.ticker,
       ELT(FLOOR(1+RAND()*3),'Bullish','Bearish','Neutral'),
       CONCAT('note on ', s.ticker)
FROM User u
JOIN Stock s ON 1=1
LIMIT 60;
