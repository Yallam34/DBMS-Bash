
insert_row(){

    if [[ -z "$CURRENT_DB" || ! -d "$CURRENT_DB" ]]; then
        msg_err "No database connected!"
        return 1
    fi

    local table_name
    read -p "Enter table name: " table_name

    if ! table_exists "$table_name"; then
        msg_err "Table does not exist!"
        return 1
    fi

    local col_count
    col_count=$(get_col_count "$table_name") || {
        msg_err "Failed to read table metadata!"
        return 1
    }

    local row_values=()
    local i

    for ((i=1; i<=col_count; i++))
    do
        local col_name
        col_name=$(get_col_name "$table_name" "$i")

        local col_type
        col_type=$(get_col_type "$table_name" "$i")

        local value
        read -p "Enter $col_name ($col_type): " value

        if ! valid_value "$col_type" "$value"; then
            msg_err "Invalid value for column '$col_name'!"
            return 1
        fi

        row_values+=("$value")
    done

    local row
    local IFS=:
    row="${row_values[*]}"

    local pk_value="${row_values[0]}"

    if pk_exists "$table_name" "$pk_value"; then
        msg_err "Primary key value already exists!"
        return 1
    fi

    if printf '%s\n' "$row" >> "$CURRENT_DB/$table_name"; then
        msg_ok "Row inserted successfully!"
        return 0
    else
        msg_err "Failed to insert row!"
        return 1
    fi
}

