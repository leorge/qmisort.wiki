The swap needs 3 copies to exchange 2 elements;
t <-- a, a <-- b, b <-- t;
where a and b are elements,
and t is a temporary space.
I think this movement to be redundant.  
Behavior of the simplest conventional quicksort is below.  

    (C, A, D, B)       Input array. Pivot is the first element C.
    (C, A, -, B)  D    Search a greater element from the 2nd position and
                       find D. Search a less element from the last
                       position and find B. Save D.
    (C, A, B, -)  D    Move B to the 3rd position.
    (C, A, B, D)       Restore D to the last position (D and B are swapped).
    (-, A, B, D)  C    No element is remained, then save the pivot C.
    (B, A, -, D)  C    Move the last less element B to the first position.
    (B, A, C, D)       Restore the pivot C (C and B are swapped)>
    (B, A), C, (D)     Divide the partition.
    (-, A), C, (D)  B  Pivot is B, and A < B then save the pivot B.
    (A, -), C, (D)  B  Move A to the first position.
    (A, B), C, (D)     Restore the pivot B (B and A are swapped).
    (A), B, C, (D)     Divide the partition (A, B).
    A, B, C, (D)       (A) has only 1 element.
    A, B, C, D         (D) has only 1 element.
I suggest to use a **hole** instead of swaps.
When an element moved away,
the position is regarded as a empty hole
like a positive hole in the electric current.
A greater or less element moves to a hole alternately,
then the hole appears moving.
The first hole is dug at a pivot element,
and the final hole is filled with the saved pivot.
Then a partition is divided into 3 partitions;
less or equal elements in the left partition,
greater or equal elements in the right partition,
and the pivot between them.  
Behavior of the simplest new quicksort is below.  

    (C, A, D, B)       Input array.
    (C, A, D, -)  B    Save the last element B as a pivot. - is a hole.
    (-, A, D, C)  B    Search a greater element from the first position,
                       and find C, then move C to the hole.
    (A, -, D, C)  B    Search a less element from the position before C,
                       and find A, then move A to the hole.
    (A, B, D, C)       Restore the pivot B to the hole.
    (A), B, (D, C)     Divide the partition.
    A, B, (D, C)       (A) has only 1 element.
    A, B, (D, -)  C    Save the last element C as a pivot.
    A, B, (-, D)  C    Move D to the hole.
    A, B, (C, D)       Restore the pivot C.
    A, B, C, (D)       Divide the partition (C, D).
    A, B, C, D         (D) has only 1 element.
The number of copies is decreased from 9 (3 swaps) to 7.  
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
Eclipse generates 2 executable programs; Debug Build and Release Build.  
The following list is a sample of terminal console operation with the Debug Build Program. 

    $ src/random.awk 15 | xargs echo  # Sample of random data
    07 01 10 14 14 05 12 01 09 00 06 13 11 08 09
    $ N=100000; src/random.awk $N | Debug/Sort -N $N -fhV 1
    arguments : -N 100000 -fhV 1
    qsort(3)      usec = 55834 call = 0     compare = 1536216 copy = 0
    qsort_first() usec = 58694 call = 64360 compare = 2099403 copy = 1163697
    quick_hole()  usec = 50152 call = 69505 compare = 2071997 copy = 796515
> src/[random.awk](https://github.com/leorge/qmisort/blob/master/random.awk)
: awk script in the src sub-directory to generate a random data.  
xargs : linux command to build and execute command lines from standard input  
echo : linux command to display a line of text  
Debug/Sort : Test program of the **Debug Build**.
Sort -? shows command options.  
qsort(3) : GNU C library.
Ver.2.19.
Calls and copies are uncountable.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
The simplest conventional quicksort using swaps called by **-f** option.  
Pivot is the first element.
The loop structure is
[optimized Quicksort](http://algs4.cs.princeton.edu/23quicksort/QuickX.java.html)
style written  
by [Robert Sedgewick](http://www.cs.princeton.edu/~rs) and
[Kevin Wayne](http://www.cs.princeton.edu/~wayne).  
[quick_hole()](https://github.com/leorge/qmisort/blob/master/quick_hole.c) :
Implemented pseudo code above,
called by **-h** option.  
-V 1 : Tracing level in Debug program.

In this project,
tabs are converted to spaces,
name of functions **qsort_xxx** is a conventional quicksort using swaps,
and **quick_xxx** is a new quicksort using a hole.  

The number of copies in quick_hole() is about **2/3** in qsort_first()
even though the number of calls and comparisons are not so different.
Processing time in microseconds (usec = xxx) is inaccurate in the Debug Build Program.
Nevertheless, quick_hole() appears faster than qsort_first().
qsort(3) is not quicksort.  

The following chart exhibits accurate performance by the **Release Build** program in various N.
**N** is the number of elements in a partition in this project.
X axis is log2(N).
Y axis is normalized ***elapsed time* / *n*log2(*n*)**,
where the elapsed time of quick_hole() at N=2^20=1M is 1.  

![hole16](https://github.com/leorge/qmisort/wiki/images/hole16.png)  
quick_hole() is the fastest.  
[Data](https://github.com/leorge/qmisort/wiki/text/hole16)
is average of 10 random data, sampled by the following command.  

    $ for i in `seq 1 10`; do echo $i; src/evaluate.sh 4 26 -fh; done

[evaluate.sh](https://github.com/leorge/qmisort/blob/master/evaluate.sh)
is a shell script that generates a random data file and
launches the Release Build Program in various size of element and various N.
In this case, size is 2^4 to 2^4 (=16),
and N is 2^12 to 2^26.  
A sample output of the Release Build Program is below.  

    $ N=1000; src/random.awk $N | Release/Sort -N $N -f
    qsort(3)      usec = 461 spread = 119  26 % [1467] (599) 595 593 590 593 476 354 353 353 352 352
    qsort(3)      usec = 358 spread = 5     1 % [373] 365 364 362 (376) 362 357 354 354 354 353 352
    qsort_first() usec = 221 spread = 0     0 % [238] (224) 222 222 221 221 221 222 221 221 221 221
The first field is a function name.
Processing time of the function are shown in the last 12 fields.
The First data enclosed by the square bracket is omitted
because it is a bit greater in every time.
Perhaps it takes a short time to load a program code into a cache memory,
therefore the first processing time of qsort(3) is the largest.
The largest value is omitted in the last 11 fields
because it may be sometimes huge in probability,
and the value is enclosed in parentheses.
4th field is average of remaining 10 data.
7th field is a sample based standard deviation (Stdev) in percentage:
Stdev / mean * 100.

    Stdev = sqrt(sum((x(i) - mean) ^ 2) / (n - 1))    (i=1,2,..,n)
Each function repeats test until stdev becomes less than 3%: Stdev / mean < 0.025.  
Stdev can be examined in another way by an awk script
[esd.awk](https://github.com/leorge/qmisort/blob/master/esd.awk).
For example, calculate the first line of qsort(3) as below.

    $ src/esd.awk 595 593 590 593 476 354 353 353 352 352
    mean = 461	esd = 119	 26 %
The processing time is the difference of time-stamps gotten by gettimeofday(3).
There is another way to get elapsed time by getrusage(3)
that obtain user CPU time and system CPU time as below.
<!-- Executable program is compiled with a symbol RUSAGE -->
    $ N=100000;  src/random.awk $N | Release/Sort -N $N 
    getrusage() : 54671 - 6636 = 48035
    getrusage() : 92003 - 54671 = 37332
    getrusage() : 129119 - 92003 = 37116
    getrusage() : 165865 - 129119 = 36746
    getrusage() : 202106 - 165865 = 36241
    getrusage() : 239479 - 202106 = 37373
    getrusage() : 276448 - 239479 = 36969
    getrusage() : 312805 - 276448 = 36357
    getrusage() : 349072 - 312805 = 36267
    getrusage() : 385775 - 349072 = 36703
    getrusage() : 422248 - 385775 = 36473
    getrusage() : 459343 - 422248 = 37095
    qsort(3) usec = 36569 spread = 326 1 % [43948] 36909 36620 36642 36130 (37333) 36920 36264 36183 36540 36413 37067
    $ src/esd.awk 37332 37116 36746 36241 36969 36357 36267 36703 36473 37095
    mean = 36730	esd = 389	  1 %
The sequence is below.

1. call gettimeofday() to get time-stamp.
1. call getrusage() to get user CPU time before sort.
1. sort.
1. call getrusage() to get user CPU time after sort.
1. call gettimeofday() to get time-stamp.

The result said that the difference of user CPU times is larger than the difference of time-stamps.
This is unexpected, but it is difficult to measure CPU time exactly.  
In this project, elapsed time is the difference of time-stamps
that contains system CPU time.
Therefore the elapsed time is not constant,
for example,
timer interrupt is active every time.
There are many messages on the window system.
Therefore Release Build Program runs on a console launched by Ctrl+Alt+F1-F6 after GUI logout,
and sorting time is calculated statistically.
Press Ctrl+Alt+F7 to return to GUI login screen.

Reference :  
Stephanie Bell.
["A Beginner’s Guide to Uncertainty of Measurement"]
(https://www.wmo.int/pages/prog/gcos/documents/gruanmanuals/UK_NPL/mgpg11.pdf).
Measurement Good Practice Guide No. 11 (Issue 2)  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)  