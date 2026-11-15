#!/usr/bin/env bash
set -euo pipefail

URL=https://www.jodidata.org
downloads=/_resources/files/downloads

curl -fsSLR --create-dirs --config - <<EOF
url    = "$URL$downloads/oil-data/jodi-oil-{country-note.xlsx,wdb-item-names-ver2017.pdf}"
output = "data/docs/jodi-oil-#1"

url    = "$URL$downloads/manuals/jodi-oil-2nd-manual.pdf"
output = "data/docs/jodi-oil-2nd-manual.pdf"

url    = "$URL/oil/support/{user-guide/data-available-in-the-jodi-oil-world-database,user-guide/assessments,definitions}.aspx"
output = "data/docs/#1.html"
EOF
