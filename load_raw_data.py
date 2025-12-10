import duckdb

csv_path = r"C:/Users/Vinit Jha/Downloads/dbt_usecase/data/bikeshare.csv"
db_path = r"C:/Users/Vinit Jha/Downloads/dbt_usecase/warehouse/bikeshare.duckdb"

con = duckdb.connect(db_path)

# Create schema and table
con.execute("CREATE SCHEMA IF NOT EXISTS raw;")
con.execute("DROP TABLE IF EXISTS raw.raw_rides;")

con.execute(f"""
    CREATE TABLE raw.raw_rides AS
    SELECT *
    FROM read_csv_auto('{csv_path}')
""")

result = con.execute("SELECT COUNT(*) FROM raw.raw_rides").fetchone()
print("Rows loaded:", result[0])
