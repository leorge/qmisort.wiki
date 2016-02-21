The swap needs 3 copies to exchange 2 elements;
t <-- a, a <-- b, b <-- t;
where a and b are elements,
and t is a temporary space.
I think this movement redundant.  
Behavior of the simplest conventional quicksort is below.  

    (C, A, D, B)    Input array. Pivot is the first element C.
    (C, A, B, D)    Search a greater element from the 2nd position and find D.
                    Search a lesser element from the last position and find B.
                    Swap D and B.
    (B, A, C, D)    All of elements are checked then swap B and the pivot C.
    (B, A), C, (D)  Divide the array to 2 partitions and the pivot.
    (A, B), C, (D)  Pivot is B, and A < B then swap A and the pivot B.
    (A), B, C, (D)  Divide the partition (A, B) to (A) and B.
    A, B, C, (D)    (A) has only 1 element.
    A, B, C, D      (D) has only 1 element.
This algorithm requires 3 swaps 9 copies.  
I invented to use a **pivot hole** instead of swaps.
When an element moved away,
the position is regarded as a empty hole
like a positive hole in the electric current.
A greater or lesser element moves to a hole alternately,
then the hole appears moving to search a pivot.
The first hole is dug at a pivot element,
and the final hole is filled with the saved pivot.
Then a partition is divided into 3 partitions;
less or equal elements in the left partition,
greater or equal elements in the right partition,
and the pivot between them.  
Behavior of the simplest new quicksort is below.  

    (C, A, D, B)      Input array.
    (C, A, D, -)  B   Save the last element B as a pivot. - is a hole.
    (-, A, D, C)  B   Search a greater element from the first position,
                      and find C, then move C to the hole.
    (A, -, D, C)  B   Search a less element from the position before C,
                      and find A, then move A to the hole.
    (A, B, D, C)      Restore the pivot B to the hole.
    (A), B, (D, C)    Divide the partition.
    A, B, (D, C)      (A) has only 1 element.
    A, B, (D, -)  C   Save the last element C as a pivot.
    A, B, (-, D)  C   Move D to the hole.
    A, B, (C, D)      Restore the pivot C.
    A, B, C, (D)      Divide the partition (C, D) to C and (D).
    A, B, C, D        (D) has only 1 element.
The number of copies is reduced to 7.  

The simplest pseudo code is below.

    Quicksort(a[], lo, hi)
        IF lo < hi
            p = Partition(a, lo, hi)
            Quicksort(a, lo, p - 1)
            Quicksort(a, p + 1, hi)

    Partition(a[], lo, hi)
        pivot = a[hi]
        hole = hi--
        WHILE lo < hole
            IF a[lo] > pivot
                a[hole] = a[lo]
                hole = lo
                WHILE hi > hole
                    IF a[hi] < pivot
                        a[hole] = a[hi]
                        hole = hi
                    hi--
            lo++
        a[hole] = pivot
        RETURN hole
A test program is written in
[**C** language](http://en.wikipedia.org/wiki/C_(programming_language))
with [Eclipse](https://sites.google.com/site/qmisort/qmisort/ubuntu/install-eclipse)
on [ubuntu 14.04 LTS](https://sites.google.com/site/qmisort/qmisort/ubuntu).
Eclipse generates 2 executable programs, Debug Build and Release Build.  
The following list is a sample of terminal console operation
with the Debug Build Program to evaluate the number of times. 

    $ src/random.awk 15 | xargs echo  # Sample of random data
    07 01 10 14 14 05 12 01 09 00 06 13 11 08 09
    $ N=100000; src/random.awk $N | Debug/Sort -N $N -fhV 1
    arguments : -N 100000 -fhV 1
    qsort(3)      usec = 55834 call = 0     compare = 1536216 copy = 0
    qsort_first() usec = 58694 call = 64360 compare = 2099403 copy = 1163697
    quick_hole()  usec = 50152 call = 69505 compare = 2071997 copy = 796515
> src/[random.awk](https://github.com/leorge/qmisort/blob/master/random.awk)
: Awk script in the src sub-directory to generate random data.  
xargs : Linux command to build and execute command lines from standard input  
echo : Linux command to display a line of text  
Debug/Sort : Test program of **Debug Build**.
Sort -? shows command options.  
qsort(3) : GNU C library.
Ver.2.19.
Calls and copies are uncountable.  
Section number 3 enclosed in parentheses means Library calls.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
The simplest conventional quicksort using swaps called by **-f** option.  
Pivot is the first element.
The loop structure is
[optimized quicksort](http://algs4.cs.princeton.edu/23quicksort/QuickX.java.html)
style written  
by [Robert Sedgewick](http://www.cs.princeton.edu/~rs) and
[Kevin Wayne](http://www.cs.princeton.edu/~wayne).  
[quick_hole()](https://github.com/leorge/qmisort/blob/master/quick_hole.c) :
Implemented pseudo code above,
called by **-h** option.  
-V 1 : Tracing level in Debug build program.

*Note in this project*:
the output tabs are converted to spaces.
Name of functions **qsort_xxx** is a conventional quicksort using swaps,
and **quick_xxx** is a new quicksort using a pivot hole.
**N** is the number of elements.  

The number of copies in quick_hole() is about **2/3** of qsort_first()
even though the number of calls and comparisons are not so different.
Processing time in microseconds (usec = xxx) is inaccurate in the Debug Build Program.  

The following chart exhibits accurate relative elapsed time
measured by the **Release Build** program in various N.
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where the value of quick_hole() at N=2^20=1M is 1.  

![hole](https://github.com/leorge/qmisort/wiki/images/hole.png)  
> [Data](https://github.com/leorge/qmisort/wiki/text/hole)

qsort_first() is the simplest quicksort that chooses the first element as a pivot,
and exchanges elements with swaps conventionally.
The loop structure is optimized quicksort style written
by Robert Sedgewick and Kevin Wayne.
quick_hole(), implemented pseudo code above, is 10% faster than qsort_first().  

A series in the chart is the average for 10 random data sequences to reduce data dependency,
and a plot is the mean of 10 elapsed time to reduce measurement error as below.
Thus, any plot is measured 100 times at least.

The following list is a sample output of the Release Build Program.  

    $ N=1000; src/random.awk $N | Release/Sort -N $N -f
    qsort(3)      usec = 461 spread = 119  26 % [1467] (599) 595 593 590 593 476 354 353 353 352 352
    qsort(3)      usec = 358 spread = 5     1 % [373] 365 364 362 (376) 362 357 354 354 354 353 352
    qsort_first() usec = 221 spread = 0     0 % [238] (224) 222 222 221 221 221 222 221 221 221 221
First field is a function name.  
4th field is the mean of elapsed times in the following continuous 12 values.
The first value enclosed by the square bracket is omitted from calculation
because it is a bit larger in every time.
Perhaps it takes a short time to load a program code into a cache memory:
therefore the first value in qsort(3) is the largest.
The largest value enclosed in parentheses is also omitted
because it may be sometimes huge in probability.
Thus the mean is the average of 10 elapsed times.  
7th field is a estimated standard deviation (Stdev),
and the following value is the percentage to the mean:
Stdev / mean * 100.

    Stdev = sqrt(sum((x(i) - mean) ^ 2) / (n - 1))    (i=1,2,..,n)
Each function repeats test until stdev becomes less than 3%: Stdev / mean < 0.025.
<!-- Thus a plot data is measured 120 times at least.  -->
Stdev can be examined by an awk script
[esd.awk](https://github.com/leorge/qmisort/blob/master/esd.awk).
For example, calculate the first line of qsort(3) as below.

    $ src/esd.awk 595 593 590 593 476 354 353 353 352 352
    mean = 461	esd = 119	 26 %
Release Build Program should be run on a console
launched by Ctrl+Alt+F1-F6 after GUI logout
to reduce noises of active processes.
Press Ctrl+Alt+F7 to return to GUI login screen.

Reference :  
Stephanie Bell.
["A Beginner’s Guide to Uncertainty of Measurement"]
(https://www.wmo.int/pages/prog/gcos/documents/gruanmanuals/UK_NPL/mgpg11.pdf).
Measurement Good Practice Guide No. 11 (Issue 2)  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Secure Quicksort](https://github.com/leorge/qmisort/wiki/Secure-Quicksort)  
