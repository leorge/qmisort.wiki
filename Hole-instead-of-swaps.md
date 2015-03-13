The conventional swap needs 3 copies to exchange 2 elements of array,
{ } <-- G, G <-- L, L <-- {G}.
G is a greater element than a pivot,
L is a less element
and { } is a temporary area.
I suggest to use a **hole** instead of swaps.
Copied source element is regarded as a empty hole
like a positive hole in the electric current.
A greater or less element moves to a hole alternately,
then a hole appear moving.
The first hole is dug at a pivot element,
and the last hole is filled with the saved pivot.  
A simplest pseudo code is below.

    hole = right;           // Select the last element as a pivot to simplify.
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
An array will be divided to less or equal elements in the left partition,
greater or equal elements in the right partition,
and a pivot between them.  

A test program and functions are written in
[**C** language](http://en.wikipedia.org/wiki/C_(programming_language))
with [Eclipse](https://sites.google.com/site/qmisort/qmisort/ubuntu/install-eclipse)
on [ubuntu 14.04 LTS](https://sites.google.com/site/qmisort/qmisort/ubuntu).
Each scheme is implemented in a respective functions.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -flV 1 > tmp$$
    $ expand -t `tail -3 tmp$$ | src/col.awk` tmp$$
    arguments : -N 100000 -flV 1
    qsort(3)      usec = 55834 call = 0     compare = 1536216 copy = 0
    qsort_first() usec = 58694 call = 64360 compare = 2099403 copy = 1163697
    qsort_hole()  usec = 50152 call = 69505 compare = 2071997 copy = 796515
    $ src/random.awk 15 | xargs echo
    07 01 10 14 14 05 12 01 09 00 06 13 11 08 09
[random.awk](https://github.com/leorge/qmisort/blob/master/random.awk)
: awk script to generate random data.  
Debug/Sort : Test program of a debugging build.
Command options are shown by **Sort -?**.  
tmp$$ : temporary file  
expand : linux command to convert tabs to spaces.  
tail : linux command to output the last part of files  
[col.awk](https://github.com/leorge/qmisort/blob/master/col.awk)
: awk script to output a list of tab positions.  
qsort(3) : GNU C library.
Calls and copies are uncountable.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
conventional quicksort, pivot is the first element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
Implemented pseudo code above.  
xargs : linux command to build and execute command lines from standard input  
echo : unix command to display a line of text  

Copies of qsort_hole() is about 2/3 of qsort_first().
Processing time in microseconds (usec = xxx) is inaccurate in a debugging build.
However, qsort_hole() appears fastest of them.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)