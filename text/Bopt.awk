#!/usr/bin/awk -f
/:[0-9]+$/ { # get types of pivot
    pivot = $1;
    sub(/:.*/, "", pivot);
    if (! match(types ":", ":" pivot ":")) {
        types = types ":" pivot;
    }
}
/^log2\(B\)/{
    if (length($0) > length(idx)) idx = $0
}
/hybrid/ {  #
    bottom = 1; min = $2;
    for (i = 3; i <= NF; i++) { # search min.
        if ($i < min) {
            bottom = i; min = $i;
        }
    }
    hybrid[pivot, bottom]++;
}
END {
    columns = split(idx, N, / +/);
    printf "%s\t", N[1];
    for (i = 2; i <= columns; i++) printf "%3d", N[i];
    print "";
    pivot = split(substr(types,2), choice, ":");
    for (p = 1; p <= pivot; p++) {
        type = choice[p];
        if (type == "r") s = "random";
        else if (type == "3") s = "median3";
        else if (type == "v") s = "various";
        else if (type == "l") s = "log2(N)";
        else exit;
        printf "%s\t", s;
        for (i = 2; i <= columns; i++) {
            j = hybrid[type, N[i]];
            if (j) printf "%3d", j;
            else printf "   ";
        }
        print "";
    }
}
