[Writing now]

    copy(pivot, tail);     // dig a hole
    hole = tail;
    char *lo = head, *hi = tail - length, *hi_head = NULL;
    for (; lo < hole; lo += length) {
        if (compare(lo, pivot) >= 0) {
        copy(hole, lo);
        hole = lo;
        for (; hi > hole; hi -= length) {
            int sign;
	    if ((sign = compare(hi, pivot)) < 0) {
                copy(hole, hi);
                hole = hi;
                hi_head = NULL;	// not equivalent then reset
            }
            else if (sign > 0) hi_head = NULL;
            else if (hi_head == NULL) hi_head = hi;	// first equal element
        }
    }
    copy(hole, pivot);  // bury the hole
    if (hi_head == NULL) hi_head = hole;