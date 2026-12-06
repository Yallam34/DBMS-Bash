#!/usr/bin/bash

# get_col_count <table>  -> prints the number of columns
get_col_count() {
    local meta="$CURRENT_DB/.$1.meta"
    [[ -f $meta ]] || return 1
    awk 'END { print NR }' "$meta"
}

# get_col_field <table> <column_name>  -> prints the column position (1,2,3...)
get_col_field() {
    local meta="$CURRENT_DB/.$1.meta"
    [[ -f $meta ]] || return 1
    local pos
    pos=$(awk -F: -v c="$2" '$1 == c { print NR; exit }' "$meta")
    [[ -n $pos ]] || return 1
    echo "$pos"
}

# get_col_name <table> <position>  -> prints the column name
get_col_name() {
    local meta="$CURRENT_DB/.$1.meta"
    [[ -f $meta ]] || return 1
    local name
    name=$(awk -F: -v n="$2" 'NR == n { print $1 }' "$meta")
    [[ -n $name ]] || return 1
    echo "$name"
}

# get_col_type <table> <position>  -> prints int or str
get_col_type() {
    local meta="$CURRENT_DB/.$1.meta"
    [[ -f $meta ]] || return 1
    local type
    type=$(awk -F: -v n="$2" 'NR == n { print $2 }' "$meta")
    [[ -n $type ]] || return 1
    echo "$type"
}

# get_pk_field <table>  -> prints the position of the PK column
get_pk_field() {
    local meta="$CURRENT_DB/.$1.meta"
    [[ -f $meta ]] || return 1
    local pos
    pos=$(awk -F: '$3 == "PK" { print NR; exit }' "$meta")
    [[ -n $pos ]] || return 1
    echo "$pos"
}

# valid_type <type> <value>  -> return 0 if the value fits the type
valid_type() {
    local type=$1 
    local value=$2
    case $type in
        int) [[ $value =~ ^-?[0-9]+$ ]] ;;
        str) [[ -n $value && $value != *:* ]] ;;
        *)   return 1 ;;
    esac
}

# pk_exists <table> <value>  -> return 0 if a row already has this PK value
pk_exists() {
    local table=$1 
    local value=$2 
    local pk
    [[ -f $CURRENT_DB/$table ]] || return 1
    pk=$(get_pk_field "$table") || return 1
    awk -F: -v f="$pk" -v v="$value" '$f == v { found = 1 } END { exit !found }' "$CURRENT_DB/$table"
}

# is_type_name <type>  -> return 0 if it is a supported column type
is_type_name() {
    [[ $1 == int || $1 == str ]]
}