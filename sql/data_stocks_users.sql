USE marketpulse;

-- Minimal users so queries work
INSERT INTO User(email, display_name, password_hash) VALUES
('a@u.com','Alice','x'),
('b@u.com','Bob','y'),
('c@u.com','Cara','z')
ON DUPLICATE KEY UPDATE display_name=VALUES(display_name);

-- Bootstrap 10 tickers (you can add more any time)
INSERT INTO Stock(ticker, name, exchange, sector) VALUES
('AAPL','Apple Inc.','NASDAQ','Tech'),
('MSFT','Microsoft Corp.','NASDAQ','Tech'),
('GOOGL','Alphabet Inc.','NASDAQ','Tech'),
('AMZN','Amazon.com Inc.','NASDAQ','Consumer'),
('TSLA','Tesla Inc.','NASDAQ','Auto'),
('NVDA','NVIDIA Corp.','NASDAQ','Tech'),
('META','Meta Platforms','NASDAQ','Tech'),
('NFLX','Netflix Inc.','NASDAQ','Media'),
('AMD','Advanced Micro Devices','NASDAQ','Tech'),
('INTC','Intel Corp.','NASDAQ','Tech')
ON DUPLICATE KEY UPDATE
  name=VALUES(name), exchange=VALUES(exchange), sector=VALUES(sector);

-- give user 1 a watchlist
INSERT INTO WatchlistEntry(user_id, ticker) VALUES
(1,'AAPL'),(1,'MSFT'),(1,'NVDA'),(1,'TSLA')
ON DUPLICATE KEY UPDATE added_at=added_at;
