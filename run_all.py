"""Run every query in sql/ and save the results as CSV in results/."""
import sqlite3, glob, os
import pandas as pd

db = sqlite3.connect("olist.db")
os.makedirs("results", exist_ok=True)
for f in sorted(glob.glob("sql/0[0-9]_*.sql")):
    if "indexes" in f:
        continue
    df = pd.read_sql(open(f).read(), db)
    df.to_csv("results/" + os.path.basename(f).replace(".sql", ".csv"), index=False)
    print(f"\n== {f}\n{df.to_string(index=False)}")
