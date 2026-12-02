#!/usr/bin/bash

get_col_count(){
    local meta="$CURRENT_DB/.$1.meta"
    [[ -f $meta ]] || return 1
    awk 'END {print NR}' "$meta" 
}

