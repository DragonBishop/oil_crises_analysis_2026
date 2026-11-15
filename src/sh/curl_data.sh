#!/usr/bin/env bash
set -euo pipefail

URL=https://www.jodidata.org
downloads=/_resources/files/downloads
csv=/oil-data/annual-csv

curl -fsSLR --create-dirs --config - <<EOF
url    = "$URL$downloads$csv/{primary/primary,secondary/secondary}year2026.csv"
output = "data/raw/#1year2026.csv"

url    = "$URL$downloads$csv/{primary,secondary}/[2002-2025].csv"
output = "data/raw/#1/#2.csv"
EOF
