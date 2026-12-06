
create_table()
{
    local table_name

    read -p "Enter table name: " table_name

    if ! valid_name "$table_name"; then
        msg_err "Invalid table name!"
        return 1
    fi

    if table_exists "$table_name"; then
        msg_err "Table already exists!"
        return 1
    fi

    if [[ -f "$CURRENT_DB/.$table_name.meta" ]]; then
        msg_err "Table metadata already exists!"
        return 1
    fi

    local col_count

    read -p "Enter number of columns: " col_count

    if [[ ! "$col_count" =~ ^[0-9]+$ ]] || [[ "$col_count" -lt 1 ]]; then
        msg_err "Invalid number of columns!"
        return 1
    fi

    local col_name
    local col_type
    local pk_name
    local pk_type

    read -p "Enter Primary Key column name: " pk_name

    if ! valid_name "$pk_name"; then
        msg_err "Invalid Primary Key name!"
        return 1
    fi

    read -p "Enter Primary Key type (int/str): " pk_type

    if ! is_type_name "$pk_type"; then
        msg_err "Invalid Primary Key type!"
        return 1
    fi

    local meta_content="$pk_name:$pk_type:PK"
    local column_names=":$pk_name:"

    for (( i=2; i<=col_count; i++ ))
    do
        read -p "Enter column $i name: " col_name

        if ! valid_name "$col_name"; then
            msg_err "Invalid column name!"
            return 1
        fi

        if [[ "$column_names" == *":$col_name:"* ]]; then
            msg_err "Column name already exists!"
            return 1
        fi

        column_names+="$col_name:"

        read -p "Enter type for $col_name (int/str): " col_type

        if ! is_type_name "$col_type"; then
            msg_err "Invalid column type!"
            return 1
        fi

        meta_content+=$'\n'"$col_name:$col_type:"
    done

    local table_file="$CURRENT_DB/$table_name"
    local meta_file="$CURRENT_DB/.$table_name.meta"

    if ! touch "$table_file"; then
        msg_err "Failed to create table data file!"
        return 1
    fi

    if ! printf '%s\n' "$meta_content" > "$meta_file"; then
        rm -f "$table_file"
        msg_err "Failed to create table metadata file!"
        return 1
    fi

    msg_ok "Table '$table_name' created successfully!"
    return 0
}

