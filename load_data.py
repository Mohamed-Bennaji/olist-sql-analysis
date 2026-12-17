"""Load the Olist CSVs (Kaggle: olistbr/brazilian-ecommerce) into a SQLite database.
Usage:  python load_data.py path/to/csv_folder   ->  creates olist.db
"""
import sqlite3, sys, os
import pandas as pd

TABLES = {
    "olist_customers_dataset": "customers",
    "olist_orders_dataset": "orders",
    "olist_order_items_dataset": "order_items",
    "olist_order_payments_dataset": "order_payments",
    "olist_order_reviews_dataset": "order_reviews",
    "olist_products_dataset": "products",
    "olist_sellers_dataset": "sellers",
    "product_category_name_translation": "category_translation",
}

def main(folder):
    if os.path.exists("olist.db"):
        os.remove("olist.db")
    db = sqlite3.connect("olist.db")
    for csv, table in TABLES.items():
        df = pd.read_csv(os.path.join(folder, csv + ".csv"))
        df.to_sql(table, db, index=False)
        print(f"{table:22s} {len(df):>8,} rows")
    db.executescript(open("sql/00_indexes.sql").read())
    db.close()

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "data")
