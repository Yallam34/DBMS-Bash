update_table()
{
    local table_name table_file tmp_file
    local pk_pos pk_name pk_val
    local col_name col_pos col_type new_val

    # 1. choose and check the table
    read -p "Enter table name: " table_name

    if ! valid_name "$table_name"; then
        msg_err "Invalid table name!"
        return 1
    fi

    if ! table_exists "$table_name"; then
        msg_err "Table does not exist!"
        return 1
    fi

    table_file="$CURRENT_DB/$table_name"

    if [[ ! -s "$table_file" ]]; then
        msg_err "Table is empty!"
        return 1
    fi

    # 2. show the columns (name, type, which one is the PK)
    echo "Columns:"
    awk '

        BEGIN{
            FS=":"
        }
        {
            if ($3 == "PK")
                print "  " $1 " (" $2 ") [PK]"
            else
                print "  " $1 " (" $2 ")"
        }

    ' "$CURRENT_DB/.$table_name.meta"

    # 3. show the existing data
    echo "Current data:"
    cat "$table_file"

    # 4. find the PK column
    pk_pos=$(get_pk_field "$table_name") || {
        msg_err "Table has no primary key!"
        return 1
    }
    pk_name=$(get_col_name "$table_name" "$pk_pos")

    # 5. find the row by PK
    read -r -p "Enter $pk_name value of the row to update: " pk_val

    if ! pk_exists "$table_name" "$pk_val"; then
        msg_err "No row with $pk_name = '$pk_val'!"
        return 1
    fi

    echo "Selected row:"
    awk -v pk="$pk_pos" -v val="$pk_val" '

        BEGIN{
            FS=":"
        }
        {
            if ($pk == val)
                print $0
        }

    ' "$table_file"

    # 6. choose the column to update
    read -p "Enter column name to update: " col_name

    col_pos=$(get_col_field "$table_name" "$col_name") || {
        msg_err "Column does not exist!"
        return 1
    }
    col_type=$(get_col_type "$table_name" "$col_pos")

    # 7. get and validate the new value
    read -r -p "Enter new value for $col_name ($col_type): " new_val

    if ! valid_type "$col_type" "$new_val"; then
        msg_err "Invalid value! '$col_name' must be of type $col_type."
        return 1
    fi

    # 8. PK uniqueness (only matters when the PK itself changes)
    if [[ "$col_pos" == "$pk_pos" && "$new_val" != "$pk_val" ]]; then
        if pk_exists "$table_name" "$new_val"; then
            msg_err "Primary key '$new_val' already exists!"
            return 1
        fi
    fi

    # 9. rewrite through a temp file, then mv
    tmp_file="$table_file.tmp"

    awk -v pk="$pk_pos" -v col="$col_pos" -v old="$pk_val" -v nv="$new_val" '

        BEGIN{
            FS=":"
            OFS=":"
        }
        {
            if ($pk == old)
                $col = nv
            print $0
        }

    ' "$table_file" > "$tmp_file"

    mv "$tmp_file" "$table_file"
    msg_ok "Row updated successfully!"
    return 0
}