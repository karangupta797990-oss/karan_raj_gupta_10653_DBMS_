#!/usr/bin/env bash
# Runs every practical and saves the output in each unit's outputs/ folder.
# Usage: bash run_all.sh            (database: dbms_practical)
# Connection settings come from PGHOST, PGUSER, PGPASSWORD.
set -e
cd "$(dirname "$0")"
DB="${1:-dbms_practical}"
createdb "$DB" 2>/dev/null || true
for f in Unit_*/Unit_*.sql; do
    dir=$(dirname "$f")
    base=$(basename "$f" .sql)
    mkdir -p "$dir/outputs"
    (cd "$dir" && psql -X -a -d "$DB" -f "$base.sql" > "outputs/$base.txt" 2>&1)
    echo "done: $f"
done
