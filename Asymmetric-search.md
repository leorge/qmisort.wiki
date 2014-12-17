[Writing now ...]  
Quicksort search elements to move.
I suggest asymmetric search in nested loop.
Outer loop search forward a greater or equal element,
and inner loop search backward a less element
and watch continuous equal elements to exclude from partitioning.
This works good for few data pattern, such as all elements are equal,
first is big, last is small, zigzag (n,1,n,1,...) and so on.

    copy(pivot, random);  // save a pivot element
    copy(random, last);   // dig a hole at the tail of array
    char *hole = last;
    char *lo = first, *hi = last - length, *hi_head = NULL;
    for (; lo < hole; lo += length) {
        if (compare(lo, pivot) >= 0) {
        copy(hole, lo);
        hole = lo;  // move a hole
        for (; hi > hole; hi -= length) {
            int sign;
            if ((sign = compare(hi, pivot)) < 0) {
                copy(hole, hi);
                hole = hi;
                hi_head = NULL;	// reset
            }
            else if (sign > 0) hi_head = NULL;  // reset
            else if (hi_head == NULL) hi_head = hi;	// first equal element
        }
    }
    copy(hole, pivot);  // bury the hole
    if (hi_head == NULL) hi_head = hole;
Elements from hole to hi_head are excluded from partitioning.

