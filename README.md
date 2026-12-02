# Bash DBMS
| Item             | Decision                                                                                                              |
| ---------------- | --------------------------------------------------------------------------------------------------------------------- |
| Root folder      | `SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"`, `DB_ROOT="$SCRIPT_DIR/databases"`                       |
| Shared variables | `DB_ROOT`, `CURRENT_DB` (the path of the connected DB)                                                                |
| Delimiter        | `:` (rejected in user input)                                                                                          |
| Data file        | `databases/<db>/<table>`, one row per line: `1:Ahmed:22`                                                              |
| Meta file        | `databases/<db>/.<table>.meta`, one line per column: `name:type:pk`, for example `id:int:PK`, `name:str:`, `age:int:` |
| Types            | `int`, `str` only; exactly one PK column, always listed first when asked for in create                                |
| Function style   | each file defines **one function**, e.g. `insert_row`; files are `source`d once at startup                            |
| Return codes     | `return 0` on success, `return 1` on error; the function prints its own messages                                      |
| Shared helpers   | `msg_ok`, `msg_err`, `valid_name`, `table_exists`, `valid_type`, `pk_exists`, `get_col_count`, `get_col_field`        |
