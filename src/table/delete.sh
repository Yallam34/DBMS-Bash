delete_from_table()
{
    local table_name col_name value
    local field type matches confirm
    local table_file tmp_file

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
    tmp_file="$table_file.tmp"

    if [[ ! -s "$table_file" ]]; then
        msg_err "Table is empty!"
        return 1
    fi

    read -p "Enter column name for the condition: " col_name

    if ! field=$(get_col_field "$table_name" "$col_name"); then
        msg_err "Column does not exist!"
        return 1
    fi

    type=$(get_col_type "$table_name" "$field")

    read -p "Enter the value of '$col_name' to delete: " value

    if ! valid_type "$type" "$value"; then
        msg_err "Value does not match column type ($type)!"
        return 1
    fi

    matches=$(awk -v f="$field" -v v="$value" '

        BEGIN{
            FS=":"
            n=0
        }
        {
            if ($f == v)
                n++
        }
        END{
            print n
        }

    ' "$table_file")

    if [[ "$matches" -eq 0 ]]; then
        msg_err "No rows match this condition!"
        return 1
    fi

    read -p "$matches row(s) will be deleted. Are you sure? (y/n): " confirm

    if [[ "$confirm" != "y" ]]; then
        msg_ok "Delete cancelled."
        return 0
    fi

    if awk -v f="$field" -v v="$value" '

        BEGIN{
            FS=":"
        }
        {
            if ($f != v)
                print $0
        }

    ' "$table_file" > "$tmp_file" \
       && mv "$tmp_file" "$table_file"; then
        msg_ok "$matches row(s) deleted successfully!"
    else
        rm -f "$tmp_file"
        msg_err "Failed to delete rows!"
        return 1
    fi
}