drop_table(){
	if [[ -z "$CURRENT_DB" || ! -d "$CURRENT_DB" ]]; then
    msg_err "No database connected!"
    return 1
fi

local table_name
read -p "Enter table name to drop: " table_name

if ! valid_name "$table_name"; then
    msg_err "Invalid table name!"
    return 1
fi

if ! table_exists "$table_name"; then
    msg_err "Table does not exist!"
    return 1
fi

local table_file="$CURRENT_DB/$table_name"
local meta_file="$CURRENT_DB/.$table_name.meta"

if [[ ! -f "$meta_file" ]]; then
    msg_err "Table metadata not found!"
    return 1
fi

if rm -- "$table_file" "$meta_file"; then
    msg_ok "Table '$table_name' dropped successfully!"
    return 0
else
    msg_err "Failed to drop table!"
    return 1
fi
}


