#!/usr/bin/bash


select_rows() {
    local table input name pos list="" wcol wtype wpos="" wval="" count i
    local -a names

    # 1. which table?
    read -r -p "Table name: " table
    if [[ -z $table ]] || ! table_exists "$table"; then
        msg_err "table '$table' does not exist"
        return 1
    fi

    # 2. which columns? (Enter = all). "list" becomes positions like 1,3
    read -r -p "Columns to show (names separated by spaces, Enter = all): " input
    if [[ -z $input ]]; then
        local count i
        count=$(get_col_count "$table")
        for (( i=1; i<=count; i++ )); do
            list+="${list:+,}$i"
        done
    else
        IFS=', ' read -r -a names <<< "$input"
        for name in "${names[@]}"; do
            pos=$(get_col_field "$table" "$name") || {
                msg_err "column '$name' does not exist"
                return 1
            }
            list+="${list:+,}$pos"
        done
    fi

    # 3. filter? (Enter = no filter)
    read -r -p "Filter column (Enter = no filter): " wcol
    if [[ -n $wcol ]]; then
        wpos=$(get_col_field "$table" "$wcol") || {
            msg_err "column '$wcol' does not exist"
            return 1
        }
        wtype=$(get_col_type "$table" "$wpos")
        read -r -p "Show rows where $wcol = " wval
        if ! valid_type "$wtype" "$wval"; then
            msg_err "'$wval' is not a valid $wtype value"
            return 1
        fi
    fi

    # 4. print: file 1 = meta (names), file 2 = data (rows)
    awk -v cols="$list" -v wpos="$wpos" -v wval="$wval" '

        BEGIN{
            FS=":"
            n=split(cols, sel, ",")     # n = number of selected columns
            rows=0
        }

        {
            if (FNR == NR)              # first file (meta): save column names
            {
                names[FNR]=$1
            }
            else                        # second file (data): save the rows
            {
                if (wpos == "" || ($wpos "") == wval)
                {
                    rows++
                    j=1
                    while (j <= n)
                    {
                        v=$(sel[j])
                        cell[rows,j]=v
                        if (length(v) > w[j])
                            w[j]=length(v)
                        j++
                    }
                }
            }
        }

        END{
            # column width = max(longest value, column name length)
            j=1
            while (j <= n)
            {
                if (length(names[sel[j]]) > w[j])
                    w[j]=length(names[sel[j]])
                j++
            }

            # header line + separator line
            header=""
            sep=""
            j=1
            while (j <= n)
            {
                if (j > 1)
                {
                    header=header " | "
                    sep=sep "-+-"
                }
                if (j < n)
                    header=header sprintf("%-" w[j] "s", names[sel[j]])
                else
                    header=header names[sel[j]]

                k=1
                while (k <= w[j])
                {
                    sep=sep "-"
                    k++
                }
                j++
            }
            print header
            print sep

            # data rows
            r=1
            while (r <= rows)
            {
                line=""
                j=1
                while (j <= n)
                {
                    if (j > 1)
                        line=line " | "
                    if (j < n)
                        line=line sprintf("%-" w[j] "s", cell[r,j])
                    else
                        line=line cell[r,j]
                    j++
                }
                print line
                r++
            }

            if (rows == 1)
                printf "(%d row)\n", rows
            else
                printf "(%d rows)\n", rows
        }

    ' "$CURRENT_DB/.$table.meta" "$CURRENT_DB/$table"
}