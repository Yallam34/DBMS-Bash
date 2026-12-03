drop_database()
{
    local db_name
    local confirm

    read -p "Enter database name to drop: " db_name

    if ! valid_name "$db_name"; then
        msg_err "Invalid database name!"
        return 1
    fi

    if [[ ! -d "$DB_ROOT/$db_name" ]]; then
        msg_err "Database does not exist!"
        return 1
    fi

    read -p "Are you sure you want to drop '$db_name'? (y/n): " confirm

    if [[ "$confirm" != "y" ]]; then
        msg_ok "Database deletion cancelled."
        return 0
    fi

    if rm -r "$DB_ROOT/$db_name"; then
        msg_ok "Database dropped successfully!"
    else
        msg_err "Failed to drop database!"
        return 1
    fi
}
