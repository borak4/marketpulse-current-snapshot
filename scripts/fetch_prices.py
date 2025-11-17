import yfinance as yf
import pandas as pd
import mysql.connector

# Connect to local MySQL
conn = mysql.connector.connect(
    host="localhost",
    user="mpuser",
    password="mp_pass",
    database="marketpulse"
)
cursor = conn.cursor()

tickers = ["AAPL", "MSFT", "NVDA", "TSLA", "AMZN", "GOOGL", "META", "NFLX", "AMD", "INTC"]

for t in tickers:
    df = yf.download(t, period="2y", interval="1d", progress=False)
    df = df.reset_index()
    for _, r in df.iterrows():
        cursor.execute("""
            INSERT INTO PriceBar(ticker, ts, open, high, low, close, volume)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE
              open=VALUES(open), high=VALUES(high),
              low=VALUES(low), close=VALUES(close), volume=VALUES(volume);
        """, (t, r["Date"], r["Open"], r["High"], r["Low"], r["Close"], int(r["Volume"])))

conn.commit()
cursor.close()
conn.close()
print("✅ Yahoo Finance price data loaded successfully.")
