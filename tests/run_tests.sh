#!/usr/bin/bash
# Test suite for Bash DBMS.  Run from anywhere:  bash tests/run_tests.sh
# Uses a temp DB_ROOT, so the real databases/ folder is never touched.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
DB_ROOT="$TEST_ROOT/databases"
mkdir -p "$DB_ROOT"
CURRENT_DB=""
trap 'rm -rf "$TEST_ROOT"' EXIT

source "$SCRIPT_DIR/lib/helpers.sh"
source "$SCRIPT_DIR/lib/validators.sh"
source "$SCRIPT_DIR/src/db/create_db.sh"
source "$SCRIPT_DIR/src/db/list_dbs.sh"
source "$SCRIPT_DIR/src/db/drop_db.sh"
source "$SCRIPT_DIR/src/db/connect_db.sh"
source "$SCRIPT_DIR/src/table/create_table.sh"
source "$SCRIPT_DIR/src/table/list_tables.sh"
source "$SCRIPT_DIR/src/table/drop_table.sh"
source "$SCRIPT_DIR/src/table/insert.sh"
source "$SCRIPT_DIR/src/table/select.sh"
source "$SCRIPT_DIR/src/table/update.sh"
source "$SCRIPT_DIR/src/table/delete.sh"

PASS=0
FAIL=0
RC=0
OUT=""

# ---------- tiny test framework ----------
ok()  { PASS=$((PASS+1)); echo "  PASS: $1"; }
bad() { FAIL=$((FAIL+1)); echo "  FAIL: $1"; [[ -n $2 ]] && echo "        $2"; }

section() { echo; echo "== $1 =="; }

# run <function> <input>  -> sets RC and OUT (runs in the current shell)
run() {
    local fn=$1 input=$2
    "$fn" <<< "$input" > "$TEST_ROOT/out" 2>&1
    RC=$?
    OUT=$(<"$TEST_ROOT/out")
}

assert_rc()       { [[ $RC -eq $1 ]] && ok "$2" || bad "$2" "expected rc=$1, got rc=$RC, output: $OUT"; }
assert_out_has()  { [[ $OUT == *"$1"* ]] && ok "$2" || bad "$2" "output did not contain '$1', output: $OUT"; }
assert_out_lacks(){ [[ $OUT != *"$1"* ]] && ok "$2" || bad "$2" "output unexpectedly contained '$1'"; }
assert_eq()       { [[ "$1" == "$2" ]] && ok "$3" || bad "$3" "expected '$2', got '$1'"; }
assert_true()     { local d=$1; shift; "$@" && ok "$d" || bad "$d"; }
assert_false()    { local d=$1; shift; "$@" && bad "$d" || ok "$d"; }
lines()           { wc -l < "$1" | tr -d ' '; }

# fresh fixture (same data as tests/sample_data.sh)
reset_db() {
    rm -rf "$DB_ROOT"
    mkdir -p "$DB_ROOT/testdb"
    printf 'id:int:PK\nname:str:\nage:int:\n' > "$DB_ROOT/testdb/.students.meta"
    printf '1:Ahmed:22\n2:Sara:25\n3:Omar:30\n' > "$DB_ROOT/testdb/students"
    CURRENT_DB="$DB_ROOT/testdb"
}

# =====================================================================
section "helpers: valid_name"
assert_true  "valid_name accepts letters/digits/underscore" valid_name "my_table1"
assert_false "valid_name rejects empty"            valid_name ""
assert_false "valid_name rejects space"            valid_name "my table"
assert_false "valid_name rejects colon (delimiter)" valid_name "a:b"
assert_false "valid_name rejects dash"             valid_name "a-b"
assert_false "valid_name rejects slash"            valid_name "../x"

# =====================================================================
section "validators: valid_type"
assert_true  "int accepts 5"        valid_type int 5
assert_true  "int accepts -5"       valid_type int -5
assert_true  "int accepts 0"        valid_type int 0
assert_false "int rejects abc"      valid_type int abc
assert_false "int rejects 1.5"      valid_type int 1.5
assert_false "int rejects empty"    valid_type int ""
assert_false "int rejects 5a"       valid_type int 5a
assert_true  "str accepts Ahmed"    valid_type str Ahmed
assert_true  "str accepts spaces"   valid_type str "Ahmed Ali"
assert_false "str rejects empty"    valid_type str ""
assert_false "str rejects colon"    valid_type str "a:b"
assert_false "unknown type rejected" valid_type float 1
assert_true  "is_type_name accepts int"   is_type_name int
assert_true  "is_type_name accepts str"   is_type_name str
assert_false "is_type_name rejects float" is_type_name float
assert_false "is_type_name rejects empty" is_type_name ""

# =====================================================================
section "validators: metadata readers"
reset_db
assert_eq "$(get_col_count students)"     "3"    "get_col_count = 3"
assert_eq "$(get_col_field students age)" "3"    "get_col_field age = 3"
assert_eq "$(get_col_field students id)"  "1"    "get_col_field id = 1"
assert_false "get_col_field unknown column fails" get_col_field students nope
assert_eq "$(get_col_name students 2)"    "name" "get_col_name 2 = name"
assert_eq "$(get_col_type students 1)"    "int"  "get_col_type 1 = int"
assert_eq "$(get_col_type students 2)"    "str"  "get_col_type 2 = str"
assert_eq "$(get_pk_field students)"      "1"    "get_pk_field = 1"
assert_false "get_col_count fails for missing table" get_col_count ghost
assert_true  "pk_exists finds existing PK" pk_exists students 2
assert_false "pk_exists misses absent PK"  pk_exists students 99
assert_false "pk_exists on missing table fails" pk_exists ghost 1
assert_true  "table_exists true for students" table_exists students
assert_false "table_exists false for ghost"   table_exists ghost

# =====================================================================
section "create_database"
reset_db
run create_database "newdb"
assert_rc 0 "creates a new database"
assert_true "directory exists" test -d "$DB_ROOT/newdb"
assert_eq "$CURRENT_DB" "$DB_ROOT/newdb" "CURRENT_DB set to new database"
run create_database "newdb"
assert_rc 1 "rejects duplicate database"
assert_out_has "already exists" "duplicate error message"
run create_database "bad name"
assert_rc 1 "rejects name with space"
run create_database ""
assert_rc 1 "rejects empty name"

# =====================================================================
section "list_databases"
rm -rf "$DB_ROOT"; mkdir -p "$DB_ROOT"
run list_databases ""
assert_out_has "No databases found" "reports empty root"
mkdir "$DB_ROOT/alpha" "$DB_ROOT/beta"
touch "$DB_ROOT/not_a_db_file"
run list_databases ""
assert_out_has   "alpha" "lists alpha"
assert_out_has   "beta"  "lists beta"
assert_out_lacks "not_a_db_file" "ignores plain files"

# =====================================================================
section "connect_database"
reset_db; CURRENT_DB=""
run connect_database "testdb"
assert_rc 0 "connects to existing db"
assert_eq "$CURRENT_DB" "$DB_ROOT/testdb" "CURRENT_DB set"
CURRENT_DB=""
run connect_database "ghost"
assert_rc 1 "rejects unknown db"
assert_eq "$CURRENT_DB" "" "CURRENT_DB unchanged on failure"
run connect_database "bad name"
assert_rc 1 "rejects invalid name"

# =====================================================================
section "drop_database"
reset_db
run drop_database $'testdb\nn'
assert_rc 0 "answer n cancels"
assert_true "db still exists after cancel" test -d "$DB_ROOT/testdb"
run drop_database $'testdb\ny'
assert_rc 0 "answer y drops"
assert_false "db directory removed" test -d "$DB_ROOT/testdb"
run drop_database "testdb"
assert_rc 1 "rejects nonexistent db"
run drop_database "bad name"
assert_rc 1 "rejects invalid name"

# =====================================================================
section "create_table"
reset_db
run create_table $'employees\n3\nid\nint\nname\nstr\nage\nint'
assert_rc 0 "creates table with 3 columns"
assert_true "data file created" test -f "$CURRENT_DB/employees"
assert_eq "$(<"$CURRENT_DB/.employees.meta")" $'id:int:PK\nname:str:\nage:int:' "meta file has correct content (PK first)"
run create_table $'employees\n1'
assert_rc 1 "rejects duplicate table"
run create_table $'bad name\n2'
assert_rc 1 "rejects invalid table name"
run create_table $'t_cols\n0'
assert_rc 1 "rejects 0 columns"
run create_table $'t_cols\nabc'
assert_rc 1 "rejects non-numeric column count"
run create_table $'t_dup\n2\nid\nint\nid\nint'
assert_rc 1 "rejects duplicate column name"
assert_false "no data file left after duplicate column" test -f "$CURRENT_DB/t_dup"
run create_table $'t_type\n2\nid\nint\nname\nfloat'
assert_rc 1 "rejects invalid column type"
assert_false "no data file left after bad type" test -f "$CURRENT_DB/t_type"
run create_table $'t_pk\n2\nbad-pk\nint'
assert_rc 1 "rejects invalid PK name"
run create_table $'t_pkt\n2\nid\nfloat'
assert_rc 1 "rejects invalid PK type"
run create_table $'str_pk\n2\ncode\nstr\nqty\nint'
assert_rc 0 "accepts str primary key"
assert_eq "$(head -1 "$CURRENT_DB/.str_pk.meta")" "code:str:PK" "str PK recorded"

# =====================================================================
section "list_tables"
CURRENT_DB=""
run list_tables ""
assert_rc 1 "fails with no database connected"
mkdir -p "$DB_ROOT/emptydb"; CURRENT_DB="$DB_ROOT/emptydb"
run list_tables ""
assert_out_has "No tables found" "reports empty db"
reset_db
run list_tables ""
assert_rc 0 "lists tables"
assert_out_has "1. students" "shows students numbered"
assert_out_lacks ".students.meta" "hides meta files"

# =====================================================================
section "drop_table"
reset_db
CURRENT_DB=""
run drop_table "students"
assert_rc 1 "fails with no database connected"
reset_db
run drop_table "ghost"
assert_rc 1 "rejects nonexistent table"
run drop_table "bad name"
assert_rc 1 "rejects invalid name"
run drop_table "students"
assert_rc 0 "drops existing table"
assert_false "data file removed" test -f "$CURRENT_DB/students"
assert_false "meta file removed" test -f "$CURRENT_DB/.students.meta"
reset_db; rm "$CURRENT_DB/.students.meta"
run drop_table "students"
assert_rc 1 "fails when metadata is missing"

# =====================================================================
section "insert_row"
reset_db
CURRENT_DB=""
run insert_row "students"
assert_rc 1 "fails with no database connected"
reset_db
run insert_row $'ghost'
assert_rc 1 "rejects nonexistent table"
run insert_row $'students\n4\nLina\n28'
assert_rc 0 "inserts valid row"
assert_eq "$(tail -1 "$CURRENT_DB/students")" "4:Lina:28" "row written in correct format"
assert_eq "$(lines "$CURRENT_DB/students")" "4" "row count is 4"
run insert_row $'students\n1\nDup\n20'
assert_rc 1 "rejects duplicate PK"
assert_out_has "already exists" "duplicate PK message"
assert_eq "$(lines "$CURRENT_DB/students")" "4" "duplicate not written"
run insert_row $'students\nabc\nX\n20'
assert_rc 1 "rejects non-int PK"
run insert_row $'students\n5\nX\nabc'
assert_rc 1 "rejects non-int age"
run insert_row $'students\n5\nA:B\n20'
assert_rc 1 "rejects str containing delimiter"
run insert_row $'students\n5\n\n20'
assert_rc 1 "rejects empty str"
run insert_row $'students\n-7\nNeg\n20'
assert_rc 0 "accepts negative int"
assert_eq "$(lines "$CURRENT_DB/students")" "5" "only valid rows were written"

# =====================================================================
section "select_rows"
reset_db
run select_rows $'students\n\n'
assert_rc 0 "select all rows"
assert_eq "$(echo "$OUT" | head -1)" "id | name  | age" "header is aligned"
assert_out_has "Ahmed" "shows Ahmed"
assert_out_has "Omar"  "shows Omar"
assert_out_has "(3 rows)" "row count footer"
run select_rows $'students\nname age\n'
assert_eq "$(echo "$OUT" | head -1)" "name  | age" "only selected columns in header"
assert_out_lacks "Ahmed:" "no raw delimiter in output"
run select_rows $'students\n\nname\nSara'
assert_out_has   "Sara" "filter keeps matching row"
assert_out_lacks "Omar" "filter drops other rows"
assert_out_has   "(1 row)" "singular footer"
run select_rows $'students\n\nname\nZed'
assert_out_has "(0 rows)" "no match gives 0 rows"
run select_rows $'students\nfoo\n'
assert_rc 1 "rejects unknown column"
run select_rows $'students\n\nage\nabc'
assert_rc 1 "rejects filter value of wrong type"
run select_rows $'students\n\nfoo\n1'
assert_rc 1 "rejects unknown filter column"
run select_rows $'ghost'
assert_rc 1 "rejects nonexistent table"

# =====================================================================
section "delete_from_table"
reset_db
run delete_from_table $'students\nid\n2\ny'
assert_rc 0 "deletes matching row"
assert_eq "$(lines "$CURRENT_DB/students")" "2" "2 rows remain"
assert_false "deleted row gone" grep -q '^2:' "$CURRENT_DB/students"
reset_db
run delete_from_table $'students\nid\n2\nn'
assert_rc 0 "cancel returns 0"
assert_eq "$(lines "$CURRENT_DB/students")" "3" "nothing deleted on cancel"
run delete_from_table $'students\nid\n99\ny'
assert_rc 1 "no match returns error"
run delete_from_table $'students\nfoo\n1\ny'
assert_rc 1 "unknown column rejected"
run delete_from_table $'students\nid\nabc\ny'
assert_rc 1 "wrong type rejected"
run delete_from_table $'ghost'
assert_rc 1 "nonexistent table rejected"
run delete_from_table $'students\nname\nOmar\ny'
assert_rc 0 "delete by non-PK column works"
assert_false "Omar gone" grep -q 'Omar' "$CURRENT_DB/students"
: > "$CURRENT_DB/students"
run delete_from_table $'students'
assert_rc 1 "empty table rejected"
assert_false "no leftover .tmp file" test -f "$CURRENT_DB/students.tmp"

# =====================================================================
section "update_table"
reset_db
run update_table $'students\n1\nname\nAhmedX'
assert_rc 0 "updates a str column"
assert_eq "$(head -1 "$CURRENT_DB/students")" "1:AhmedX:22" "row 1 updated"
assert_eq "$(sed -n 2p "$CURRENT_DB/students")" "2:Sara:25" "other rows untouched"
run update_table $'students\n1\nage\n40'
assert_eq "$(head -1 "$CURRENT_DB/students")" "1:AhmedX:40" "updates an int column"
run update_table $'students\n1\nid\n10'
assert_rc 0 "changes PK to a free value"
assert_eq "$(head -1 "$CURRENT_DB/students")" "10:AhmedX:40" "PK changed"
run update_table $'students\n10\nid\n2'
assert_rc 1 "rejects PK change to existing value"
assert_out_has "already exists" "duplicate PK message"
run update_table $'students\n10\nid\n10'
assert_rc 0 "setting PK to its own value is allowed"
run update_table $'students\n2\nage\nxx'
assert_rc 1 "rejects wrong type"
assert_eq "$(sed -n 2p "$CURRENT_DB/students")" "2:Sara:25" "row unchanged after rejected update"
run update_table $'students\n99'
assert_rc 1 "rejects nonexistent PK value"
run update_table $'students\n2\nfoo'
assert_rc 1 "rejects unknown column"
run update_table $'ghost'
assert_rc 1 "rejects nonexistent table"
assert_false "no leftover .tmp file" test -f "$CURRENT_DB/students.tmp"
: > "$CURRENT_DB/students"
run update_table $'students'
assert_rc 1 "empty table rejected"

# =====================================================================
section "smoke test: dbms.sh main menu (on a temp copy of the repo)"
cp -r "$SCRIPT_DIR" "$TEST_ROOT/repo"
rm -rf "$TEST_ROOT/repo/databases" "$TEST_ROOT/repo/.git"
SMOKE_OUT=$(printf '1\nsmokedb\nn\n2\n5\n' | bash "$TEST_ROOT/repo/dbms.sh" 2>&1)
OUT="$SMOKE_OUT"
assert_out_has "Database created successfully" "main menu: create database"
assert_out_has "smokedb" "main menu: list shows the new database"
assert_out_has "Goodbye" "main menu: exit"
assert_true "database directory created on disk" test -d "$TEST_ROOT/repo/databases/smokedb"

# =====================================================================
echo
echo "=============================="
echo "  PASSED: $PASS    FAILED: $FAIL"
echo "=============================="
[[ $FAIL -eq 0 ]]