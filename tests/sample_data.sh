#!/usr/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB_ROOT="$SCRIPT_DIR/databases"

mkdir -p "$DB_ROOT/testdb"

cat > "$DB_ROOT/testdb/.students.meta" <<EOF
id:int:PK
name:str:
age:int:
EOF

cat > "$DB_ROOT/testdb/students" <<EOF
1:Ahmed:22
2:Sara:25
3:Omar:30
EOF

echo "testdb created with table students"