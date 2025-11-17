USE marketpulse;

-- Enable local CSV loads if needed
-- SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/ABSOLUTE/PATH/prices.csv'
REPLACE INTO TABLE PriceBar
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(ticker, ts, open, high, low, close, volume);
