msg_ok() {
    echo "$1"
}

msg_err() {
    echo "Error: $1"
}
valid_name() {
    local name="$1"

    if [[ $name =~ ^[a-zA-Z0-9_]+$ ]]; then
   	return 0
    else
   	return 1
    fi
}
table_exists(){
    local table_name="$1"
    local table_path="$CURRENT_DB/$table_name"

    if [[ -f "$table_path" ]]; then
        return 0
    else
        return 1
    fi
}
