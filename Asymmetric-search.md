Quicksort searches greater or less elements to exchange.
I suggest asymmetric search in nested loop.
Outer loop search forward a greater or equal element,
and inner loop search backward a less element
and watch continuous equal elements to exclude from partitioning.
This works good for few data pattern, 
such as all elements are equal,
first is big,
last is small,
zigzag (n,1,n,1,...)
and so on.  
The following code is a pseudo-code like in
[wikipedia](https://en.wikipedia.org/wiki/Quicksort#Algorithm).  

    copy(pivot, random);  // save a random or middle element as a pivot
    copy(random, last);   // dig a hole at the rightmost of array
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

Inspection result: N=100000  
[same data](https://github.com/leorge/qmisort/blob/master/nnnn.awk) : n, n, ..., n  

    qsort(3)        usec = 18396  call = 0   compare = 815024   copy = 0
    qsort_random()  usec = 1380   call = 1   compare = 99999    copy = 4
[last is small](https://github.com/leorge/qmisort/blob/master/nnn1.awk) : n, n, ..., n, 1  

    qsort(3)        usec = 13194  call = 0   compare = 815040   copy = 0
    qsort_random()  usec = 2497   call = 2   compare = 156236   copy = 10
[few data](https://github.com/leorge/qmisort/blob/master/nn11.awk) : n, ..., n, 1, ..., 1  

    qsort(3)        usec = 12460  call = 0   compare = 815024   copy = 0
    qsort_random()  usec = 3327   call = 3   compare = 199996   copy = 100009
[first is big](https://github.com/leorge/qmisort/blob/master/n111.awk) : n, 1, 1, 1, ..., 1  

    qsort(3)        usec = 20091  call = 0   compare = 915007   copy = 0
    qsort_random()  usec = 1421   call = 1   compare = 99999    copy = 4
[first and last is big](https://github.com/leorge/qmisort/blob/master/n11n.awk) : n, 1, ..., 1, n  

    qsort(3)        usec = 14198  call = 0   compare = 915007   copy = 0
    qsort_random()  usec = 3132   call = 12  compare = 248022   copy = 48
[zigzag](https://github.com/leorge/qmisort/blob/master/n1n1.awk) : n, 1, n, 1, ..., n, 1  

    qsort(3)        usec = 18081  call = 0   compare = 1209216  copy = 0
    qsort_random()  usec = 3781   call = 3   compare = 199996   copy = 50012
qsort(3) : GNU C library.  
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c) :
random or middle pivot quicksort.
When the depth of division reached to 6th, choice of pivot is changed from random to middle.
rand() is called 31(=1+2+4+8+16) times.
A heavy function is **not expensive** while recursion is shallow
and the function is out of loop.
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Intentional data](https://github.com/leorge/qmisort/wiki/Intentional-data)