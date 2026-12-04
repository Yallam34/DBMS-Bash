list_tables(){
	   if [[ -z "$CURRENT_DB" || ! -d "$CURRENT_DB" ]]; then
    msg_err "No database connected!"
    return 1
fi

local tables=("$CURRENT_DB"/*)
local table_file
local count=0

for table_file in "${tables[@]}"; do
    if [[ -f "$table_file" ]]; then
        count=$((count + 1))
        echo "$count. ${table_file##*/}"
    fi
done


if [[ $count -eq 0 ]]; then
    msg_ok "No tables found."
    return 0
fi

msg_ok "Tables listed successfully."
return 0
}
