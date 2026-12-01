# Bash DBMS

## Team
- A: lib/helpers.sh, dbms.sh, db_menu.sh, src/db/*, create/list/drop table, insert
- B: lib/validators.sh, select, delete, update, tests/sample_data.sh, bonus, docs

## Contract (do NOT change without telling the other person)
| Item | Decision |
|---|---|
| Root | `SCRIPT_DIR`, `DB_ROOT="$SCRIPT_DIR/databases"` |
| Shared vars | `DB_ROOT`, `CURRENT_DB` (full path of connected DB) |
| Delimiter | `:` (rejected in user input) |
| Data file | `databases/<db>/<table>` one row per line: `1:Ahmed:22` |
| Meta file | `databases/<db>/.<table>.meta`, one line per column: `name:type:pk` (`id:int:PK`, `name:str:`) |
| Types | `int`, `str`; exactly one PK column, first in the file |
| Functions | one function per file, files are `source`d by dbms.sh |
| Return codes | `0` success, `1` error; the function prints its own messages |
| Helpers | `msg_ok msg_err valid_name table_exists valid_type pk_exists get_col_count get_col_field` |

## Run
    ./dbms.sh
