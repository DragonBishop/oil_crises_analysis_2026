#!/usr/bin/env bash
# inspect the downloaded .csvs with duckdb

set -euo pipefail
DATA_DIR="$(dirname "$0")/../../data/raw"

duckdb -bail -c "
 COPY (
   SELECT *
   FROM read_csv('${DATA_DIR}/**/*.csv', union_by_name = true)
   LIMIT 20
 ) TO '/dev/stdout' (FORMAT CSV, HEADER true);
 " > "${DATA_DIR}/../sample.csv"

duckdb -bail -c "DESCRIBE SELECT * FROM read_csv('${DATA_DIR}/**/*.csv', union_by_name = true);"
