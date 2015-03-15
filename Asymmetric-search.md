An issue of repeated input of a several data can't be solved by the choice of pivot.  
Repeated [**same** data](https://github.com/leorge/qmisort/blob/master/nnnn.awk) is one of them.
[3-way partitioning](http://algs4.cs.princeton.edu/23quicksort/Quick3way.java.html)
is a solution that divide a partition to 3 partitions of
less-than, equal-to, and greater-than a pivot elements.
However,
**watching continuous equal elements** to exclude from partitioning
is enough to avoid quadratic.  
The following pseudo code is modified
[previous pseudo code](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps).

    hole = left + (depth++ < CUTOFF ? random(right-left+1) : ((right-left)/2));
    pivot = a[hole];        // Save an element as a pivot
    a[hole] = a[right]; hole = right;   // dig a hole at the last position
    hi = hole - 1;          // Initialize for inner loop
    eq = -1;                // Initialize continuous equal elements
    for (lo = left; lo < hole; lo++) {  // search forward
        if (a[lo] >= pivot) {   // a greater or equal element
            a[hole] = a[lo]; hole = lo; // move a hole
            for (; hi > hole; hi--) {   // search a lesser element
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
Equal elements in a[hole..eq] is excluded from partitioning if eq != -1.
Else, a[hole] is excluded.  

For a same data:

    $ N=10000; src/nnnn.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 2320   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 707869 call = 9999 compare = 49995000 copy = 19998
    qsort_random() usec = 170    call = 1    compare = 9999     copy = 4
Calls in qsort_random() is **1** because all of equal elements are continued.  

Note that outer loop searches a greater or equal element,
and inner loop searches a lesser element.
This **asymmetric** search in nested loop solves an issue of zigzag data.
Asymmetric search divides an array to 3 partitions, less, equal,
and greater **or equal** elements.  
For [zigzag](https://github.com/leorge/qmisort/blob/master/n1n1.awk) data
(n, 1, n, 1, ..., n, 1) :  

    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 5851   call = 0    compare = 96164    copy = 0
    qsort_hole()   usec = 549617 call = 7500 compare = 37502499 copy = 17500
    qsort_random() usec = 389    call = 3    compare = 19996    copy = 5012
    $ for i in `seq 1 20`; do N=100; src/n1n1.awk $N | Debug/Sort -N $N -rV 1
    > sleep 1; done | awk '/random/ {print $7}' | xargs echo
    5 3 4 3 3 4 5 6 3 3 5 5 5 9 3 7 4 5 4 3
When a pivot is 1, exchange occurs up to once.
When a pivot is n, most of 1 and n are exchanged,
and the partition is divided to (1,1,...,1) and (n,n,...,n).
So, calls in qsort_random() is at least 3.  

For [half & half](https://github.com/leorge/qmisort/blob/master/nn11.awk) data 
(n,.., n, 1,.., 1) :  

    $ N=10000; src/nn11.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 2423   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 694327 call = 9999 compare = 49995000 copy = 24998
    qsort_random() usec = 533    call = 3    compare = 19996    copy = 10009
For shuffled data :  

    $ N=10000; src/nn11.awk $N | shuf | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3633   call = 0    compare = 94818    copy = 0
    qsort_hole()   usec = 557737 call = 8744 compare = 37474224 copy = 20000
    qsort_random() usec = 1393   call = 6    compare = 49966    copy = 5041
shuf : linux command to generate random permutations  

For shuffled 3 data :  

    $ N=10000; for i in `seq 1 $N`; do echo 11111; echo 55555; echo 99999;
    > done | shuf | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3282   call = 0    compare = 104204   copy = 0
    qsort_hole()   usec = 259467 call = 8894 compare = 18141072 copy = 23304
    qsort_random() usec = 757    call = 5    compare = 26667    copy = 7773
Elapsed time is very small.
Comparisons in qsort_random() is less than qsort(3).  

For repeated 100 data 100 times and shuffled :    

    $ for i in `seq 0 99`; do for j in `seq -w 0 99`; do echo $j; done; done |
    > shuf | Debug/Sort -N 10000 -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3923 call = 0    compare = 120223 copy = 0
    qsort_hole()   usec = 9265 call = 8754 compare = 510311 copy = 46538
    qsort_random() usec = 2364 call = 256  compare = 104979 copy = 32200
    $ for k in `seq 1 20`; do for i in `seq 0 99`; do for j in `seq -w 0 99`
    > do echo $j; done; done | shuf | Debug/Sort -N 10000 -rV 1; done |
    > awk '/random/ {print $7}' | xargs echo
    257 237 250 249 257 241 242 253 247 233 242 245 239 242 238 221 253 243 260 260

Calls in 3-way Quicksort would be 99.
However, about 250 calls in qsort_random() is small enough.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
