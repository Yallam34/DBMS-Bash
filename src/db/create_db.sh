create_database()
{
    local db_name

    read -p "Enter database name: " db_name

    if ! valid_name "$db_name"; then
        msg_err "Invalid database name!"
        return 1
    fi

    if [[ -d "$DB_ROOT/$db_name" ]]; then
        msg_err "Database already exists!"
        return 1
    fi

    if mkdir "$DB_ROOT/$db_name"; then
        msg_ok "Database created successfully!"
        CURRENT_DB="$DB_ROOT/$db_name"
    else
        msg_err "Failed to create database!"
        return 1
    fi
}
