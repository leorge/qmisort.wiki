The conventional swap needs 3 copies to exchange 2 elements of array:
{ } <-- G, G <-- L, L <-- {G}.
{ } is a temporary area,
G is an element that is greater than or equal to a pivot,
and L is less or equal.
I suggest to use a **hole** instead of swaps.
Copied element is regarded as a empty hole
like a positive hole in the electric current.
A greater or smaller element moves to a hole alternately,
then a hole appears moving.
The first hole is dug at a pivot element,
and the final hole is filled with the saved pivot.  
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
An array is divided into less or equal elements in the left partition,
greater or equal elements in the right partition,
and the pivot between them.  

A test program and functions are written in
[**C** language](http://en.wikipedia.org/wiki/C_(programming_language))
with [Eclipse](https://sites.google.com/site/qmisort/qmisort/ubuntu/install-eclipse)
on [ubuntu 14.04 LTS](https://sites.google.com/site/qmisort/qmisort/ubuntu).
Each conventional quicksort algorithm is implemented in a respective functions.

    $ src/random.awk 15 | xargs echo  # Sample of random data
    07 01 10 14 14 05 12 01 09 00 06 13 11 08 09
    $ N=100000; src/random.awk $N | Debug/Sort -N $N -fhD 1
    arguments : -N 100000 -fhD 1
    qsort(3)      usec = 55834 call = 0     compare = 1536216 copy = 0
    qsort_first() usec = 58694 call = 64360 compare = 2099403 copy = 1163697
    qsort_hole()  usec = 50152 call = 69505 compare = 2071997 copy = 796515
src/[random.awk](https://github.com/leorge/qmisort/blob/master/random.awk)
: awk script to generate random data in src subdirectory.  
xargs : linux command to build and execute command lines from standard input  
echo : linux command to display a line of text  
Debug/Sort : Test program of the debugging build.
**Sort -?** shows command options.  
qsort(3) : GNU C library.
Calls and copies are uncountable.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
simplest conventional quicksort with swaps called by **-f** option.
Pivot is the first element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c) :
prototype of the hole scheme called by **-h** option.  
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

The following chart exhibits accurate performance in various N by the **Release Build** Program.
X axis is log2(N).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort_hole() at N=2^20=1M is 1.  

![hole16](https://github.com/leorge/qmisort/wiki/images/hole16.png)  
qsort_hole() is the fastest.  
[Data](https://github.com/leorge/qmisort/wiki/text/hole16)
is the average of 10 results by the following command.  
  
    $ for i in `seq 1 10`; do echo $i; src/evaluate.sh 4 26 -fh; done

evaluate.sh is a shell script that generates a random data file and
execute the Release Build Program in various size of element and various N.
In this case, size is from 2^4 up to 2^4 (=16),
and N is from 2^12 up to 2^26.  
Sample output of the Release Build Program is below.  

    $ N=1000; src/random.awk $N | Release/Sort -N $N -f
    qsort(3)      usec = 461 spread = 119  26 % [1467] (599) 595 593 590 593 476 354 353 353 352 352
    qsort(3)      usec = 358 spread = 5     1 % [373] 365 364 362 (376) 362 357 354 354 354 353 352
    qsort_first() usec = 221 spread = 0     0 % [238] (224) 222 222 221 221 221 222 221 221 221 221
[**explain above**]  

***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Next] : [Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)  
