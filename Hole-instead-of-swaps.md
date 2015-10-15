The conventional swap needs 3 copies to exchange 2 elements of array;
t <-- a, a <-- b, b <-- t;
where a and b are elements,
and t is a temporary space.  
Behavior of the simplest conventional quicksort is below.  

    (C, A, D, B)       Input array. Pivot is the first element C.
    (C, A, -, B)  D    Search a larger element from the 2nd position and
                       find D. Search a smaller element from the last
                       position and find B. Save D.
    (C, A, B, -)  D    Move B to the 3rd position.
    (C, A, B, D)       Restore D to the last position (D and B are swapped).
    (-, A, B, D)  C    No element is remained, then save the pivot C.
    (B, A, -, D)  C    Move the last smaller element B to the first position.
    (B, A, C, D)       Restore the pivot C (C and B are swapped)>
    (B, A), C, (D)     Divide the partition.
    (-, A), C, (D)  B  Pivot is B, and A < B then save the pivot B.
    (A, -), C, (D)  B  Move A to the first position.
    (A, B), C, (D)     Restore the pivot B (B and A are swapped).
    (A), B, C, (D)     Divide the partition (A, B).
    A, B, C, (D)       (A) has only 1 element.
    A, B, C, D         (D) has only 1 element.
Swapping is redundant.
I suggest to use a **hole** instead of swaps.
When an element moved away,
the position is regarded as a empty hole
like a positive hole in the electric current.
A larger or smaller element moves to a hole alternately,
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
    (-, A, D, C)  B    Search a larger element from the first position,
                       and find C, then move C to the hole at the last position.
    (A, -, D, C)  B    Search a smaller element from the position before C,
                       and find A, then move A to the hole at the first position.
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
A test program and functions are written in
[**C** language](http://en.wikipedia.org/wiki/C_(programming_language))
with [Eclipse](https://sites.google.com/site/qmisort/qmisort/ubuntu/install-eclipse)
on [ubuntu 14.04 LTS](https://sites.google.com/site/qmisort/qmisort/ubuntu).
Eclipse generates 2 executable programs; Debug build and Release build.  
The following list is a sample of terminal console operation with the Debug build program. 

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
Debug/Sort : Test program of the **Debug build**.
Sort -? shows command options.  
qsort(3) : GNU C library.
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
Processing time in microseconds (usec = xxx) is inaccurate in the Debug build program.
Nevertheless, quick_hole() appears faster than qsort_first().  

The following chart exhibits accurate performance in various N by the **Release Build** Program.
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
The 10th field, enclosed by the square bracket,
and the following 11 fields are elapsed time of the function.
First data in the 10th field is omitted
because every first processing time is a bit larger.
Perhaps it takes a short time to load a program code into a cache memory,
therefore the first elapsed time of qsort(3) is the largest.
The largest value enclosed in parentheses in the last 11 data also is omitted,
because it may be sometimes huge.
If a function uses a random number,
processing time may be huge in probability.
4th field is average of remaining 10 data,
and the 7th field is a sample based standard deviation (Stdev) in percentage:
Stdev / mean * 100.

    Stdev = sqrt(sum((x(i) - mean) ^ 2) / (n - 1))    (i=1,2,..,n)
Each function test repeats until stdev becomes less than 3%: Stdev / mean < 0.025.  
Stdev can be examined by an awk script esd.awk.
For example, that calculates the first line of qsort(3) as below.

    $ src/esd.awk 595 593 590 593 476 354 353 353 352 352
    mean = 461	esd = 119	 26 %
> [esd.awk](https://github.com/leorge/qmisort/blob/master/esd.awk)
: calculate **e**stimated **s**tandard **d**eviation.

Even if a function doesn't use a random number,
the processing time is not constant because operating system (OS) handles hardware interrupts.
While the Release build program is launched on the terminal console in the single user mode of linux,
timer interrupt is active.
And there is many interrupts on the window system.
Therefore in this project,
Release build program runs on a console launched by Ctrl+Alt+F1-F6 after GUI logout.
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