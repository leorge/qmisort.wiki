The conventional swap needs three copies to exchange two elements,
**t <-- a, a <-- b, b <-- t**.
Here, **a** and **b** is the elements to be exchanged,
and **t** is a temporary area.
I think this is a waste of time.
I suggest **hole** method instead of swapping method.
This name is liken to the "Positive hole" in the electric current.  
The simplest procedure is below.  

1. Copy a last element to a temporary area as a pivot. Then a hole is dug.
1. Search forward a greater element until a hole.
1. If not found then go to 9.
1. Copy the element to the hole. Then the found position is a new hole.
1. Search backward a less element until a hole.
1. If not found then go to 9.
1. Copy the element to the hole. Then the found position is a new hole.
1. Go to 2.
1. Restore the pivot to the last hole.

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
    qsort(3)     usec = 51168 call = 0     compare = 1536082 copy = 0
    qsort_med3() usec = 60954 call = 58236 compare = 2012272 copy = 1317234
    qsort_hole() usec = 50234 call = 69448 compare = 2006355 copy = 803493
qsort(3) : GNU C library.  
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
conventional median-of-3 quicksort.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
hole method quicksort, pivot is a last element.  
However, time complexity of qsort_hole() in the worst case is quadratic.
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric searrch](https://github.com/leorge/qmisort/wiki/Asymmetric-search)
