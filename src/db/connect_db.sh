connect_database()
{
    local db_name

    read -p "Enter database name to connect: " db_name

    if ! valid_name "$db_name"; then
        msg_err "Invalid database name!"
        return 1
    fi

    if [[ ! -d "$DB_ROOT/$db_name" ]]; then
        msg_err "Database does not exist!"
        return 1
    fi

    CURRENT_DB="$DB_ROOT/$db_name"
msg_ok "Connected to database '$db_name' successfully!"
}
