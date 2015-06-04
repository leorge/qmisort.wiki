The conventional swap needs 3 copies to exchange 2 elements of array:
{ } <-- G, G <-- L, L <-- {G}.
{ } is a temporary area,
G is an element that is greater than or equal to a pivot,
and L is less or equal.
I suggest to use a **hole** instead of swaps.
Copied element is regarded as a empty hole
like a positive hole in the electric current.
A greater or lesser element moves to a hole alternately,
then a hole appears moving.
The first hole is dug at a pivot element,
and the final hole is filled with the saved pivot.  
The simplest code is below.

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
An array will be divided into less or equal elements in the left partition,
greater or equal elements in the right partition,
and the pivot will be between them.  

A test program and functions are written in
[**C** language](http://en.wikipedia.org/wiki/C_(programming_language))
with [Eclipse](https://sites.google.com/site/qmisort/qmisort/ubuntu/install-eclipse)
on [ubuntu 14.04 LTS](https://sites.google.com/site/qmisort/qmisort/ubuntu).
Each conventional quick sort algorithm is implemented in a respective functions.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -fhD 1
    arguments : -N 100000 -fhD 1
    qsort(3)      usec = 55834 call = 0     compare = 1536216 copy = 0
    qsort_first() usec = 58694 call = 64360 compare = 2099403 copy = 1163697
    qsort_hole()  usec = 50152 call = 69505 compare = 2071997 copy = 796515
    $ src/random.awk 15 | xargs echo
    07 01 10 14 14 05 12 01 09 00 06 13 11 08 09
src/[random.awk](https://github.com/leorge/qmisort/blob/master/random.awk)
: awk script to generate random data in src subdirectory.  
Debug/Sort : A test program of the debugging build.
Command options are shown by **Sort -?**.  
qsort(3) : GNU C library.
Calls and copies are uncountable.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
simplest conventional quick sort with swaps, pivot is the first element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
prototype of the hole scheme.  
xargs : linux command to build and execute command lines from standard input  
echo : linux command to display a line of text  
Loop structure of qsort_first() is not 
[Kernighan and Ritchie](http://algs4.cs.princeton.edu/23quicksort/QuickKR.java.html)
style, but 
[optimized Quicksort](http://algs4.cs.princeton.edu/23quicksort/QuickX.java.html)
style of
[Robert Sedgewick](http://www.cs.princeton.edu/~rs) and
[Kevin Wayne](http://www.cs.princeton.edu/~wayne).  

Calls and comparisons of qsort_hole() are not so different to qsort_first().
However, copies of qsort_hole() is about **2/3** of qsort_first().  
Processing time in microseconds (usec = xxx) is inaccurate in the debugging build program.
Nevertheless, qsort_hole() appears faster than qsort_first().  

The following chart exhibits performance in various N by the **Release Build** Program.
X axis is log2(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) at N=2^20=1M is 1.  

![scheme16](https://github.com/leorge/qmisort/wiki/images/scheme16.png)  
qsort_hole() is the fastest.  
[Data](https://github.com/leorge/qmisort/wiki/text/scheme16)
is the average of 10 results by the following command.  
  
    $ for i in `seq 1 10`; do echo $i; src/evaluate.sh 4 26 -fh; done

evaluate.sh is a shell script that generates a random data file and
execute the Release Build Program in various size of element and various N.
In this case, size is 2^4 up to 2^4 (=16),
and N is 2^12 up to 2^26.  
Sample output of the Release Build Program is below.  

    $ N=1000; src/random.awk $N | Release/Sort -N $N -f
    qsort(3)      usec = 461 spread = 119  26 % [1467] (599) 595 593 590 593 476 354 353 353 352 352
    qsort(3)      usec = 358 spread = 5     1 % [373] 365 364 362 (376) 362 357 354 354 354 353 352
    qsort_first() usec = 221 spread = 0     0 % [238] (224) 222 222 221 221 221 222 221 221 221 221
[**explain above**]  

Time complexity of both qsort_first() and qsort_hole() are quadratic for sorted data.
Because every partition is divided into a last/first element and others.
Thus number of elements decreases by one such as n-1, n-2, n-3....
Thus, amount of comparisons is about (N^2)/2 times.
This is represented to *O*(*n*^2) in
[big O notation](https://en.wikipedia.org/wiki/Big_O_notation).

    $ for N in 1000 2000 3000; do seq -w 1 $N | Debug/Sort -N $N -fhD 1; done
    arguments : -N 1000 -fhD 1
    qsort(3)      usec = 262   call = 0    compare = 4932    copy = 0
    qsort_first() usec = 7730  call = 999  compare = 501498  copy = 0
    qsort_hole()  usec = 7697  call = 999  compare = 499500  copy = 1998
    arguments : -N 2000 -fhD 1
    qsort(3)      usec = 248   call = 0    compare = 10864   copy = 0
    qsort_first() usec = 43514 call = 1999 compare = 2002998 copy = 0
    qsort_hole()  usec = 37155 call = 1999 compare = 1999000 copy = 3998
    arguments : -N 3000 -fhD 1
    qsort(3)      usec = 1276  call = 0    compare = 16828   copy = 0
    qsort_first() usec = 72553 call = 2999 compare = 4504498 copy = 0
    qsort_hole()  usec = 60178 call = 2999 compare = 4498500 copy = 5998
seq : linux command to print a sequence of numbers. 
-w option equalize width by padding with leading zeroes.  

<!-- Comparisons of qsort_hole() is (N-1)+(N-2)+...+1=N(N-1)/2.  
Comparisons of qsort_first() is (N+1)+N+(N-1)+...+3=(N+2)(N+1)/2-2-1.  -->

Choice of another element as a pivot solve the issue.
For example, middle, median-of-3, random etc.  

    $ N=3000; seq -w 1 $N | Debug/Sort -N $N -fd3haV r -L 1 -D 1
    arguments : -N 3000 -fd3haV r -L 1 -D 1
    qsort(3)       usec = 542   call = 0    compare = 16828   copy = 0
    qsort_first()  usec = 73319 call = 2999 compare = 4504498 copy = 0
    qsort_middle() usec = 727   call = 1976 compare = 31916   copy = 11856
    qsort_med3()   usec = 1169  call = 1976 compare = 33449   copy = 11856
    qsort_hole()   usec = 65297 call = 2999 compare = 4498500 copy = 5998
    hybrid_array() usec = 1112  call = 1919 compare = 33582   copy = 6837
[qsort_middle](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Conventional Quicksort with swaps. Pivot is the middle element.  
[qsort_med3](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Conventional Quicksort with swaps. Pivot is the median of the first, middle and last elements.  
[hybrid_array](https://github.com/leorge/qmisort/blob/master/hybrid_array.c) :
hybrid sorting of quick sort and another algorithm with hole scheme.  
-V r -L 1 : Options for hybrid_array().
Pivot is a random element while N > 1. Thus, not hybrid.
Random number is generated once in the Release Build Program,
each time in the Debug Build Program.

Comparisons of qsort_middle(), qsort_med3() and hybrid_array() are reduced.
<!-- qsort_middle() and qsort_med3() swap the first and middle elements twice in every recursive call,
and a swap copies 3 times,
thus number of copies is 6 times of calls 1976*6 = 11856.
Copies of qsort_hole() is twice of calls (=N-1).
Calls and copies of hybrid_array() is not so different to qsort_hole().  -->

The following chart exhibits accurate elapsed time for random data.  
![middle16](https://github.com/leorge/qmisort/wiki/images/middle16.png)  
Data  is [here](https://github.com/leorge/qmisort/wiki/text/middle16)  
random pivot is hybrid_array, the option is same to above.
qsort_hole() is the fastest,
because qsort_hole() is the simplest and do nothing to choose a pivot.
To choose a pivot at random,
N\*random_number is calculated in every recursive call.
Random_number is a double variable,
Thus, the calculation is floating point processing.
It is expensive than fixed point processing.  
In the conventional quick sort,
qsort_first() is faster than qsort_middle(),
because qsort_first() is the simplest.
qsort_med3() is faster than qsort_first() when N is large.
Probably, effect of median of 3 is not appeared while N is small.

***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)