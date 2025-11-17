-- Create DB and use it
CREATE DATABASE IF NOT EXISTS marketpulse
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE marketpulse;

-- 1) Users
CREATE TABLE IF NOT EXISTS User (
  user_id       INT AUTO_INCREMENT PRIMARY KEY,
  email         VARCHAR(255) UNIQUE,
  display_name  VARCHAR(255),
  password_hash VARCHAR(255),
  created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2) Stocks
CREATE TABLE IF NOT EXISTS Stock (
  ticker   VARCHAR(16) PRIMARY KEY,
  name     VARCHAR(255),
  exchange VARCHAR(32),
  sector   VARCHAR(64)
);

-- 3) News articles (fixed key length issue)
CREATE TABLE IF NOT EXISTS NewsArticle (
  article_id   INT AUTO_INCREMENT PRIMARY KEY,
  source_name  VARCHAR(255),
  title        VARCHAR(512),
  url          VARCHAR(1024),
  published_at DATETIME,
  UNIQUE KEY uq_news_url (url(255))   -- only index first 255 chars to avoid key too long error
);

-- 4) Price bars (time series)
CREATE TABLE IF NOT EXISTS PriceBar (
  bar_id INT AUTO_INCREMENT PRIMARY KEY,
  ticker VARCHAR(16) NOT NULL,
  ts     DATETIME    NOT NULL,
  open   DECIMAL(12,4),
  high   DECIMAL(12,4),
  low    DECIMAL(12,4),
  close  DECIMAL(12,4),
  volume BIGINT,
  FOREIGN KEY (ticker) REFERENCES Stock(ticker),
  -- enforce one bar per (ticker, ts) so REPLACE/UPSERT works
  UNIQUE KEY uq_pricebar_ticker_ts (ticker, ts),
  INDEX idx_pricebar_ticker_ts (ticker, ts)
);

-- 5) Watchlist entries (User ↔ Stock)
CREATE TABLE IF NOT EXISTS WatchlistEntry (
  user_id  INT NOT NULL,
  ticker   VARCHAR(16) NOT NULL,
  added_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, ticker),
  FOREIGN KEY (user_id) REFERENCES User(user_id),
  FOREIGN KEY (ticker)  REFERENCES Stock(ticker)
);

-- 6) Stock annotations (user notes)
CREATE TABLE IF NOT EXISTS StockAnnotation (
  annotation_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id       INT NOT NULL,
  ticker        VARCHAR(16) NOT NULL,
  sentiment     VARCHAR(32),
  note          VARCHAR(1000),
  created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES User(user_id),
  FOREIGN KEY (ticker)  REFERENCES Stock(ticker)
);

-- 7) User tags on headlines (for a specific stock)
CREATE TABLE IF NOT EXISTS HeadlineTag (
  tag_id     INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT         NOT NULL,
  article_id INT         NOT NULL,
  ticker     VARCHAR(16) NOT NULL,
  sentiment  VARCHAR(32),
  note       VARCHAR(1000),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id)    REFERENCES User(user_id),
  FOREIGN KEY (article_id) REFERENCES NewsArticle(article_id),
  FOREIGN KEY (ticker)     REFERENCES Stock(ticker),
  INDEX idx_headlinetag_article (article_id),
  INDEX idx_headlinetag_ticker (ticker)
);

-- 8) Article mentions stock (join table)
CREATE TABLE IF NOT EXISTS ArticleMention (
  mention_id INT AUTO_INCREMENT PRIMARY KEY,
  article_id INT         NOT NULL,
  ticker     VARCHAR(16) NOT NULL,
  relevance  DECIMAL(6,3),
  FOREIGN KEY (article_id) REFERENCES NewsArticle(article_id),
  FOREIGN KEY (ticker)     REFERENCES Stock(ticker),
  -- prevent duplicate (article,ticker) links so REPLACE/UPSERT works
  UNIQUE KEY uq_article_ticker (article_id, ticker),
  INDEX idx_articlemention_ticker (ticker)
);
