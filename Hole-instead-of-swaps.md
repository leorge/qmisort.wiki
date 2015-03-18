The conventional swap needs 3 copies to exchange 2 elements of array,
{ } <-- G, G <-- L, L <-- {G}.
G is a greater element than a pivot,
L is a lesser element
and { } is a temporary area.
I suggest to use a **hole** instead of swaps.
Copied source element is regarded as a empty hole
like a positive hole in the electric current.
A greater or lesser element moves to a hole alternately,
then a hole appears moving.
The first hole is dug at a pivot element,
and the last hole is filled with the saved pivot.  
The simplest pseudo code is below.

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
Each algorithm is implemented in a respective functions.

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
Debug/Sort : Test program of the debugging build.
Command options are shown by **Sort -?**.  
tmp$$ : temporary file  
expand : linux command to convert tabs to spaces.  
tail : linux command to output the last part of files  
[col.awk](https://github.com/leorge/qmisort/blob/master/col.awk)
: awk script to output a list of tab positions.  
qsort(3) : GNU C library.
Calls and copies are uncountable.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
simplest conventional Quicksort with swaps, pivot is the first element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
Implemented pseudo code above.  
xargs : linux command to build and execute command lines from standard input  
echo : unix command to display a line of text  

qsort_first() corresponds approximately to qsort_hole(),
because both function chooses the first/last element as a pivot:
first or last is not essential.
Differences are exchanging scheme and loop structure.  
Comparisons of qsort_first() is nearly equal to qsort_hole().
However, Copies in qsort_hole() is about **2/3** of qsort_first().
Processing time in microseconds (usec = xxx) is inaccurate in a debugging build.
Nevertheless, qsort_hole() appears faster than qsort_first().

Following charts exhibits accurate elapsed time of sorting functions in various element size and N
with release build program.
X axis is log(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) in 16 bytes/element and N=2^20(=1Mega) is 1.  

![hole16](https://github.com/leorge/qmisort/wiki/images/hole16.png)  
All of series seem parallel,
nevertheless difference is increased.
Followings table is a partial
[data](https://github.com/leorge/qmisort/wiki/text/hole16)
of this chart.  

    size=16     20     21     22      23      24      25       26
    qsort       316773 677528 1422912 2999205 6214064 13038397 27058092
    qsort_first 328755 687733 1452648 3025856 6353609 13221666 27773296
    qsort_hole  292240 616391 1318918 2737139 5814026 12098912 25651490
Differences in 2^26 elements are greater than a processing time in 2^20.  
Note that the **ratio** is explicit whereas the difference is implicit in each N.  
qsort_hole() is the fastest.  
![hole64](https://github.com/leorge/qmisort/wiki/images/hole64.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/hole64).  
qsort(3) is arised.
It is mentioned in the page of
[index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting).  
![hole1024](https://github.com/leorge/qmisort/wiki/images/hole1024.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/hole1024).  
qsort_hole() is faster than qsort_first() in every charts.  
qsort(3) is the fastest, because it is a index sorting of merge sort in this case.
Size of an element affects in processing time.  

Time complexity of qsort_hole() and qsort_first() is quadratic for Sorted data,
because every partition is divided to a last/first element and others.
Thus number of elements decreases one as n-1, n-2, n-3....
When a number of elements is N, a pivot is compared N-1 times.
Thus, amount of comparisons is about (N^2)/2 times.
This is represented to *O*(*n*^2) in
[big O notation](https://en.wikipedia.org/wiki/Big_O_notation).

    $ for N in 1000 2000 3000; do seq -w 1 $N | Debug/Sort -N $N -flV 1; done
    arguments : -N 1000 -flV 1
    qsort(3)      usec = 262   call = 0    compare = 4932    copy = 0
    qsort_first() usec = 7730  call = 999  compare = 501498  copy = 0
    qsort_hole()  usec = 7697  call = 999  compare = 499500  copy = 1998
    arguments : -N 2000 -flV 1
    qsort(3)      usec = 248   call = 0    compare = 10864   copy = 0
    qsort_first() usec = 43514 call = 1999 compare = 2002998 copy = 0
    qsort_hole()  usec = 37155 call = 1999 compare = 1999000 copy = 3998
    arguments : -N 3000 -flV 1
    qsort(3)      usec = 1276  call = 0    compare = 16828   copy = 0
    qsort_first() usec = 72553 call = 2999 compare = 4504498 copy = 0
    qsort_hole()  usec = 60178 call = 2999 compare = 4498500 copy = 5998
seq : linux command to print a sequence of numbers. 
-w option equalize width by padding with leading zeroes.  

Choice of another element as a pivot solve the issue.
For example, middle, median-of-3, random etc.
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c)
choose a pivot at **random**.
Random function is not expensive if the use of random is limited in the depth of recursive call.  

    pivot = a[left + (depth++ < CUTOFF ? random(right-left+1) : ((right-left)/2))];
If CUTOFF is 5, random function is called 31 (=1+2+4+8+16) times.  
When the depth reached to CUTOFF, the pivot selection changes to middle element.

    $ N=3000; seq -w 1 $N | Debug/Sort -N $N -fdlrV 1 | tee tmp$$
    arguments : -N 3000 -fdlrV 1
    qsort(3)       usec = 525   call = 0    compare = 16828   copy = 0
    qsort_first()  usec = 73056 call = 2999 compare = 4504498 copy = 0
    qsort_middle() usec = 840   call = 1976 compare = 31916   copy = 11856
    qsort_hole()   usec = 58628 call = 2999 compare = 4498500 copy = 5998
    qsort_random() usec = 635   call = 1720 compare = 32457   copy = 6442
[qsort_middle](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Conventional Quicksort. Pivot is a middle element.  
Comparisons in qsort_random() is reduced from qsorst_hole().  
qsort_random() corresponds to qsort_middle().
qsort_middle() swaps the first and middle elements twice in every recursive call,
and a swap copies 3 times,
thus number of copies is 6 times of calls `1976*6 = 11856`.  
Differences are exchanging scheme and loop structure.
Loop structure qsort_first() and qsort_middle() are not 
[Kernighan and Ritchie](http://algs4.cs.princeton.edu/23quicksort/QuickKR.java.html)
style, but 
[optimized Quicksort](http://algs4.cs.princeton.edu/23quicksort/QuickX.java.html)
style of
[Robert Sedgewick](http://www.cs.princeton.edu/~rs) and
[Kevin Wayne](http://www.cs.princeton.edu/~wayne).


Compare performance for random data.

    $ for i in `seq 1 5`; do N=10000; src/random.awk $N |
    > Debug/Sort -N $N -dlrV 1; sleep 1; done | grep -ve qsort.3.
    arguments : -N 10000 -dlrV 1
    arguments : -N 10000 -dlrV 1
    qsort_middle() usec = 5055 call = 6369 compare = 167397 copy = 111963
    qsort_hole()   usec = 4179 call = 6959 compare = 154337 copy = 64873
    qsort_random() usec = 4410 call = 6297 compare = 155754 copy = 72113
    arguments : -N 10000 -dlrV 1
    qsort_middle() usec = 6546 call = 6362 compare = 162364 copy = 112542
    qsort_hole()   usec = 3370 call = 6977 compare = 149297 copy = 65919
    qsort_random() usec = 4150 call = 6249 compare = 151978 copy = 71885
    arguments : -N 10000 -dlrV 1
    qsort_middle() usec = 5625 call = 6370 compare = 161846 copy = 112428
    qsort_hole()   usec = 4245 call = 6919 compare = 164732 copy = 64422
    qsort_random() usec = 3696 call = 6284 compare = 152064 copy = 72644
    arguments : -N 10000 -dlrV 1
    qsort_middle() usec = 5329 call = 6383 compare = 160677 copy = 111477
    qsort_hole()   usec = 3570 call = 6964 compare = 169281 copy = 64425
    qsort_random() usec = 3715 call = 6292 compare = 152475 copy = 72272
    arguments : -N 10000 -dlrV 1
    qsort_middle() usec = 4594 call = 6369 compare = 161699 copy = 112563
    qsort_hole()   usec = 4155 call = 6945 compare = 153499 copy = 64963
    qsort_random() usec = 4294 call = 6312 compare = 160209 copy = 72256
Comparisons in qsort_hole() and qsort_random() are nearly equal.
Copies in qsort_random() is about copies in qsort_hole() + calls in qsort_random(),
because a last element is saved at the beginning of every recursive calls.  

Following charts exhibits accurate elapsed time.  
![random16](https://github.com/leorge/qmisort/wiki/images/random16.png)  
![random64](https://github.com/leorge/qmisort/wiki/images/random64.png)  
![random1024](https://github.com/leorge/qmisort/wiki/images/random1024.png)  
Data : [16](https://github.com/leorge/qmisort/wiki/text/random16),
[64](https://github.com/leorge/qmisort/wiki/text/random64),
[1024](https://github.com/leorge/qmisort/wiki/text/random1024) bytes/element  
qsort_middle() is the slowest, because a number of copies is much more than that of qsort_hole().
qsort_random() is a bit slower than qsort_hole(),
because qsort_hole() is simplest.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)