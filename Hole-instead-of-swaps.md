The conventional swap needs 3 copies to move 2 array elements,
t <-- G, G <-- L, L <-- t.
**G** is a greater element than a pivot,
**L** is a less element
and **t** is a temporary area.
I suggest to use a **hole** instead of swaps.
Hole is an empty element like a positive hole in the electric current.
A greater or less element move to a hole alternately,
then a hole appears to be moving.
The first hole is dug at a pivot element.  
Simplest pseudo code is below.

    hole = right;           // Select a last element as a pivot to simplify.
    pivot = a[hole];        // Save an element to dig a hole
    hi = hole - 1;          // Initialize for inner loop
    for (lo = left; lo < hole; lo++) {  // search a greater element
        if (a[lo] > pivot) {
            a[hole] = a[lo]; hole = lo; // move a hole
            for (; hi > hole; hi--) {   // search a less element
                if (a[hi] < pivot) {    // symmetric comparison
                    a[hole] = a[hi]; hole = hi;  // move a hole
                }
            }
        }
    }
    a[hole] = pivot;  // fill the final hole
An array is divided to less or equal elements in the left partition,
and greater or equal elements in the right partition,
and a pivot between them.  

A test program is written in C language with 
[Eclipse](https://sites.google.com/site/qmisort/qmisort/ubuntu/install-eclipse)
on [ubuntu 14.04 LTS](https://sites.google.com/site/qmisort/qmisort/ubuntu).
Each algorithm is implemented in a function.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -3lV 1 > tmp$$
    $ s=tmp$$; expand -t `tail -3 $s | src/col.awk` $s
    arguments : -N 100000 -3lV 1
    qsort(3)     usec = 51168 call = 0     compare = 1536082 copy = 0
    qsort_med3() usec = 60954 call = 58236 compare = 2012272 copy = 1317234
    qsort_hole() usec = 50234 call = 69448 compare = 2006355 copy = 803493
[random.awk](https://github.com/leorge/qmisort/blob/master/random.awk)
: awk script to generate random data.  
Debug/Sort : Debug build test program.
Command options are shown by **Sort -?**.  
expand : unix command to convert tabs to spaces.  
[col.awk](https://github.com/leorge/qmisort/blob/master/col.awk)
: awk script to output a list of tab positions.  
qsort(3) : GNU C library.
Calls and copies are uncountable.  
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
conventional median-of-3 quicksort.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
Implemented pseudo code above.  

Copies of qsort_hole() is about 2/3 of qsort_med3().
Elapsed time in microseconds(usec = xxx) is unreliable in the Debug build program.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric searrch](https://github.com/leorge/qmisort/wiki/Asymmetric-search)