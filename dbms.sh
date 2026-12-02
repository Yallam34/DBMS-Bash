#!/usr/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DB_ROOT="$SCRIPT_DIR/databases"

mkdir -p "$DB_ROOT"

CURRENT_DB=""

echo "Database Root: $DB_ROOT"
echo "Current Database: $CURRENT_DB"

source "$SCRIPT_DIR/lib/helpers.sh"

msg_ok "Welcome to Bash DBMS"

while true
do
    echo "Bash DBMS is running"
    break
done
