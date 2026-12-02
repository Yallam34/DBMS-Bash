list_databases()
{
    local db
    local found=false

    for db in "$DB_ROOT"/*
    do
        if [[ -d "$db" ]]; then
            found=true
            echo "$(basename "$db")"
        fi
    done

    if [[ "$found" == false ]]; then
        msg_err "No databases found!"
    fi
}
