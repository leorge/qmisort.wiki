An issue of repeated a several data can't be solved by the choice of pivot.
For example, repeated same data is one of them.

    $ N=10000; for i in `seq 1 $N`; do echo 99999; done | Debug/Sort -N $N -lV 1
    arguments : -N 10000 -lV 1
    qsort(3)     usec = 1946   call = 0    compare = 64608    copy = 0
    qsort_hole() usec = 669145 call = 9999 compare = 49995000 copy = 19998
[3-way partitioning](http://algs4.cs.princeton.edu/23quicksort/Quick3way.java.html)
is a solution that divide a partition to 3 partitions,
less, equal, and greater elements.
However,
**watching continuous equal elements** to exclude from partitioning
is enough to avoid quadratic.  
**Asymmetric** search in nested loop solve an issue of zigzag data input.
Outer loop search forward a greater or equal element,
and inner loop search backward a less element.

    hole = left + (depth++ < CUTOFF ? random(right-left+1) : ((right-left)/2));
    pivot = a[hole];        // Save an element as a pivot
    a[hole] = a[right]; hole = right;   // dig a hole at the last position
    hi = hole - 1;          // Initialize for inner loop
    eq = -1;                // Initialize continuous equal element
    for (lo = left; lo < hole; lo++) {  // search forward
        if (a[lo] >= pivot) {   // a greater or equal element
            a[hole] = a[lo]; hole = lo; // move a hole
            for (; hi > hole; hi--) {   // search a less element
                cmp = compare(a[hi], pivot);
                if (cmp < 0) {    // a[i] is less than the pivot
                    a[hole] = a[hi]; hole = hi;  // move a hole
                    eq = -1;  // reset
                }
                else if (cmp > 0) eq = -1;   // reset
                else if (eq < 0) eq = hi;    // first position of equal element
            }
        }
    }
    a[hole] = pivot;  // fill the final hole
This divide an array to 3 partitions, less, equal,
and greater **or equal** elements.
Equal elements in a[hole..eq] can be excluded from partitioning if eq != -1.
Else, a[hole] can be excluded.  

Examine several repeated elements.
All of comparisons below in qsort_hole() is huge.    
[same data](https://github.com/leorge/qmisort/blob/master/nnnn.awk) : n, n, ..., n  

    $ N=10000; src/nnnn.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 2320   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 707869 call = 9999 compare = 49995000 copy = 19998
    qsort_random() usec = 170    call = 1    compare = 9999     copy = 4
[zigzag](https://github.com/leorge/qmisort/blob/master/n1n1.awk) : n, 1, n, 1, ..., n, 1  

    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 5851   call = 0    compare = 96164    copy = 0
    qsort_hole()   usec = 549617 call = 7500 compare = 37502499 copy = 17500
    qsort_random() usec = 389    call = 3    compare = 19996    copy = 5012
[half & half](https://github.com/leorge/qmisort/blob/master/nn11.awk) : n,.., n, 1,.., 1

    $ N=10000; src/nn11.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 2423   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 694327 call = 9999 compare = 49995000 copy = 24998
    qsort_random() usec = 533    call = 3    compare = 19996    copy = 10009
Shuffle :

    $ N=10000; src/nn11.awk $N | shuf | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3633   call = 0    compare = 94818    copy = 0
    qsort_hole()   usec = 557737 call = 8744 compare = 37474224 copy = 20000
    qsort_random() usec = 1393   call = 6    compare = 49966    copy = 5041
shuf : linux command to generate random permutations  

Shuffle 3 data

    $ N=10000; for i in `seq 1 $N`; do echo 11111; echo 55555; echo 99999;
    > done | shuf | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3282   call = 0    compare = 104204   copy = 0
    qsort_hole()   usec = 259467 call = 8894 compare = 18141072 copy = 23304
    qsort_random() usec = 757    call = 5    compare = 26667    copy = 7773
Elapsed time is very small.
Comparisons in qsort_random() is less than qsort(3).  

Repeat 100 data 100 times and shuffle  

    $ for i in `seq 0 99`; do for j in `seq -w 0 99`; do echo $j; done; done |
    > shuf | Debug/Sort -N 10000 -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3923 call = 0    compare = 120223 copy = 0
    qsort_hole()   usec = 9265 call = 8754 compare = 510311 copy = 46538
    qsort_random() usec = 2364 call = 256  compare = 104979 copy = 32200  
Calls in 3-way quicksort would be 99.
However, 256 calls in qsort_random() is small enough.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Intentional data](https://github.com/leorge/qmisort/wiki/Intentional-data)  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  