The conventional swap needs three copies to exchange two elements.
The operation is  t <-- a, a <-- b, b <-- t.
Here, a and b is the elements to exchange, and t is a temporary area.
I think this is a waste of time.  
I suggest **hole** method in the following instead of swapping method.
This name is liken to the "Positive hole" in the electric current.  

1. Choose an element as a pivot.  
1. Copy the pivot to a temporary area. Then a hole is dug.  
1. Copy a last element to the hole. Then the last position is a new hole.  
1. Search forward an element greater than or equal to the pivot until a hole.  
1. Copy the element to the hole. Then the found position is a new hole.  
1. Search backward an element less than the pivot until a hole.  
1. Copy the element to the hole. Then the found position is a new hole.  
1. Jump to 4 or exit loop if there is no element to search.  

The following code is written in C.

    char *hole = last;  // Select a last element as a pivot to simplify.
    copy(pivot, hole);  // Dig a hole
    char *lo = first, *hi = hole - length; // length : size of an element
    for (; lo < hole; lo += length) {
    if (compare(lo, pivot) >= 0) {
        copy(hole, lo);  // Bury the hole
        hole = lo;       // New hole
        for (; hi > hole; hi -= length) {
            if (compare(hi, pivot) < 0) {     // Asymmetric comparison
                copy(hole, hi);
                hole = hi;
            }
        }
    }
    copy(hole, pivot);	// This element is excluded from partitioning.

As a result, number of copies are decreased in about 2/3. N=10000.

    qsort(3)      usec = 2779    call = 0      compare = 120404   copy = 0
    qsort_trad()  usec = 3354    call = 9999   compare = 204579   copy = 109428
    qsort_tail()  usec = 2335    call = 6787   compare = 156026   copy = 66886

qsort(3) : GNU C library.  
[qsort_trad()](https://github.com/leorge/qmisort/blob/master/qsort_trad.c) :
conventional median-of-3 quicksort.  
[qsort_tail()](https://github.com/leorge/qmisort/blob/master/qsort_tail.c) :
hole method quicksort, pivot is a last element.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric searrch](https://github.com/leorge/qmisort/wiki/Asymmetric-search)