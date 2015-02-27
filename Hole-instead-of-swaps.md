The conventional swap needs three copies to exchange two elements,
**t <-- a, a <-- b, b <-- t**.
Here, **a** and **b** is the elements to be exchanged,
and **t** is a temporary area.
I think this is a waste of time.  
I suggest **hole** method instead of swapping method.
This name is liken to the "Positive hole" in the electric current.  
The simplest procedure is below.  

1. Choose a last element as a pivot.  
1. Copy the pivot to a temporary area. Then a hole is dug.  
1. Search forward an element greater than the pivot until a hole.  
1. Copy the element to the hole. Then the found position is a new hole.  
1. Search backward an element less than the pivot until a hole.  
1. Copy the element to the hole. Then the found position is a new hole.  
1. Jump to 3 or exit loop if there is no element to search.  

The following code is written in C.

    char *hole = last;  // Select a last element as a pivot to simplify.
    copy(pivot, hole);  // Dig a hole
    char *lo = first, *hi = hole - length; // length : size of an element
    for (; lo < hole; lo += length) {      // search forward
        if (comp(lo, pivot) > 0) {
            copy(hole, lo);
            hole = lo;
            for (; hi > hole; hi -= length) {    // search backward
                if (comp(hi, pivot) < 0) {  // symmetric comparison
                    copy(hole, hi);
                    hole = hi;
                }
            }
        }
    }
    copy(hole, pivot);  // restore the pivot

As a result, number of copies are decreased in about 2/3.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -3lV 1 | tee tmp$$
    arguments : -N 100000 -3lV 1
    qsort(3)     usec = 54858 call = 0     compare = 1536385 copy = 0
    qsort_med3() usec = 59387 call = 58224 compare = 2025639 copy = 1319634
    qsort_last() usec = 52238 call = 69460 compare = 2111989 copy = 799307

qsort(3) : GNU C library.  
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
conventional median-of-3 quicksort.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
hole method quicksort, pivot is a last element.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric searrch](https://github.com/leorge/qmisort/wiki/Asymmetric-search)
