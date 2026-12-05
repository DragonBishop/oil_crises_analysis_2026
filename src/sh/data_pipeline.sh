#!/usr/bin/env bash
# data_pipeline.sh: curl HTTP get on JODI data, process data with Duckdb
# Stream into database with cnpg plugin. Not idempotent.

set -euo pipefail
cd "$(dirname "$0")/../.."

URL=https://www.jodidata.org
downloads=/_resources/files/downloads
csv=/oil-data/annual-csv

data_pipeline () {
local kind=$1

curl -fsSL --fail-early --retry 3 --config - <<EOF |
url = "$URL$downloads$csv/$kind/[2002-2025].csv"
url = "$URL$downloads$csv/$kind/${kind}year2026.csv"
EOF

duckdb -bail -c "
COPY (
  SELECT
    REF_AREA, TIME_PERIOD, ENERGY_PRODUCT, FLOW_BREAKDOWN,
    UNIT_MEASURE, OBS_VALUE, ASSESSMENT_CODE
  FROM read_csv('/dev/stdin', header = true, auto_detect = false, columns = {
    'REF_AREA': 'VARCHAR', 'TIME_PERIOD': 'VARCHAR', 'ENERGY_PRODUCT': 'VARCHAR',
    'FLOW_BREAKDOWN': 'VARCHAR', 'UNIT_MEASURE': 'VARCHAR', 'OBS_VALUE': 'VARCHAR',
    'ASSESSMENT_CODE': 'VARCHAR'})
  WHERE REF_AREA <> 'REF_AREA'
) TO '/dev/stdout' (FORMAT CSV, HEADER true);
" |

kubectl cnpg psql postgres-cluster -n databases \
    --tty=false --stdin=true \
    -- -d data_science -X -v ON_ERROR_STOP=1 -1 \
    -c "CREATE SCHEMA IF NOT EXISTS hormuz_crisis;
        CREATE TABLE IF NOT EXISTS hormuz_crisis.crude_oil_drawdown_$kind (
          ref_area varchar,
          time_period varchar,
          energy_product varchar,
          flow_breakdown varchar,
          unit_measure varchar,
          obs_value varchar,
          assessment_code bigint
        );" \
    -c "COPY hormuz_crisis.crude_oil_drawdown_$kind
    FROM STDIN WITH (FORMAT CSV, HEADER true);"
}

main () {
  data_pipeline primary
  data_pipeline secondary
}

main
