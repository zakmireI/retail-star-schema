"""Run every file in sql/ in order and print the last result of each."""
from pathlib import Path

import duckdb

con = duckdb.connect("retail.duckdb")  # the database is one local file

for file in sorted(Path("sql").glob("*.sql")):
    print(f"\n== {file.name}")
    result = con.execute(file.read_text(encoding="utf-8"))
    print([column[0] for column in result.description])
    for row in result.fetchall():
        print([str(value) for value in row])

con.close()
