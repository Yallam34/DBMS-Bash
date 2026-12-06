
#!/usr/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DB_ROOT="$SCRIPT_DIR/databases"

mkdir -p "$DB_ROOT"

CURRENT_DB=""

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
source "$SCRIPT_DIR/db_menu.sh"
source "$SCRIPT_DIR/src/table/select.sh"
source "$SCRIPT_DIR/src/table/update.sh"
source "$SCRIPT_DIR/src/table/delete.sh"

msg_ok "Welcome to Bash DBMS"

while true
do
    echo "========== Bash DBMS =========="
    echo "1. Create Database"
    echo "2. List Databases"
    echo "3. Connect To Database"
    echo "4. Drop Database"
    echo "5. Exit"

    read -r -p "Enter your choice: " choice || { echo; echo "Goodbye!"; break; }

    echo "You selected: $choice"

    case $choice in
        1)
            if create_database; then
                read -p "Do you want to manage this database now? (y/n): " answer

                if [[ "$answer" == "y" ]]; then
                    database_menu
                fi
            fi
            ;;

        2)
            list_databases
            ;;

        3)
            if connect_database; then
                database_menu
            fi
            ;;

        4)
            drop_database
            ;;

        5)
            echo "Goodbye!"
            break
            ;;

        *)
            echo "Invalid choice!"
            ;;
    esac
done

