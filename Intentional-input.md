Time complexity of both qsort_first() and quick_hole() are quadratic
for sorted data or sorted data in reverse order;
represented as *O*(*n*^2) in
[big O notation](https://en.wikipedia.org/wiki/Big_O_notation).
Because every partition is divided into a last/first element and others.
Thus number of elements decreases by one such as n-1, n-2, n-3....
Thus, amount of comparisons is about (N^2)/2 times.

    $ src/sorted.awk 12 | xargs echo   # output sample of sorted data
    00 01 02 03 04 05 06 07 08 09 10 11
    $ for N in 1000 2000 3000; do src/sorted.awk $N |
    > Debug/Sort -N $N -fhV 1; done
    arguments : -N 1000 -fhV 1
    qsort(3)      usec = 262   call = 0    compare = 4932    copy = 0
    qsort_first() usec = 7730  call = 999  compare = 501498  copy = 0
    quick_hole()  usec = 7697  call = 999  compare = 499500  copy = 1998
    arguments : -N 2000 -fhV 1
    qsort(3)      usec = 248   call = 0    compare = 10864   copy = 0
    qsort_first() usec = 43514 call = 1999 compare = 2002998 copy = 0
    quick_hole()  usec = 37155 call = 1999 compare = 1999000 copy = 3998
    arguments : -N 3000 -fhV 1
    qsort(3)      usec = 1276  call = 0    compare = 16828   copy = 0
    qsort_first() usec = 72553 call = 2999 compare = 4504498 copy = 0
    quick_hole()  usec = 60178 call = 2999 compare = 4498500 copy = 5998
    $ src/reverse.awk 12 | xargs echo  # Sorted data in reverse order
    11 10 09 08 07 06 05 04 03 02 01 00
    $ N=3000; src/reverse.awk $N | Debug/Sort -N $N -fhV 1
    arguments : -N 3000 -fhV 1
    qsort(3)      usec = 1052  call = 0    compare = 18076   copy = 0
    qsort_first() usec = 70917 call = 2999 compare = 4502998 copy = 4500
    quick_hole()  usec = 61432 call = 2999 compare = 4498500 copy = 7498
> [sorted.awk](https://github.com/leorge/qmisort/blob/master/sorted.awk) : 
print a sequence of numbers (0..$N-1).  
[reverse.awk](https://github.com/leorge/qmisort/blob/master/reverse.awk) : 
print a sequence of numbers in reverse order($N-1..0).  

The number of comparisons in quick_hole() is (N-1)+(N-2)+...+1=N(N-1)/2.  
<!-- Comparisons of qsort_first() is (N+1)+N+(N-1)+...+3=(N+2)(N+1)/2-2-1. -->

Choice of another element as a pivot solves the issue.
For example, middle, median-of-3, random etc.  

    $ N=3000; src/sorted.awk $N | Debug/Sort -N $N -fd3hrV 1
    arguments : -N 3000 -fd3hrV 1
    qsort(3)       usec = 1390  call = 0    compare = 16828   copy = 0
    qsort_first()  usec = 69254 call = 2999 compare = 4504498 copy = 0
    qsort_middle() usec = 651   call = 1976 compare = 31916   copy = 11856
    qsort_med3()   usec = 617   call = 1976 compare = 32681   copy = 11856
    quick_hole()   usec = 57965 call = 2999 compare = 4498500 copy = 5998
    quick_random() usec = 631   call = 1857 compare = 32665   copy = 6713
> [qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Conventional Quicksort using swaps called by **-d** option.
Pivot is the middle element.  
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Conventional Quicksort using swaps called by **-3** option.
Pivot is median of the first, middle and last elements.  

The number of comparisons are reduced in qsort_middle(), qsort_med3() and quick_random().

However, qsort_middle() has a weak point.
[middle.pl](https://github.com/leorge/qmisort/blob/master/middle.pl)
generates a killer data for it.  
(1, 5001, 3, 7501, 5, ..., 4997, 7499, 4999, 9375, 0, 2, 4, 6, ... , 9994, 9996, 9998)  

    $ src/middle.pl 12 | xargs echo
    01 07 03 11 05 09 00 02 04 06 08 10
    $ N=10000; src/middle.pl $N | Debug/Sort -N $N -drV 1
    arguments : -N 10000 -drV 1
    qsort(3)       usec = 3523   call = 0    compare = 95808    copy = 0
    qsort_middle() usec = 822688 call = 9999 compare = 50014998 copy = 29997
    quick_random() usec = 3287   call = 6577 compare = 138535   copy = 49709

Also qsort_med3() has a weak point.
[median3.awk](https://github.com/leorge/qmisort/blob/master/median3.awk)
generates a killer data for it.  
(1, 2,..., n-2, n-1, 0)  

    $ src/median3.awk 12 | xargs echo
    01 02 03 04 05 06 07 08 09 10 11 00
    $ N=10000; src/median3.awk $N | Debug/Sort -N $N -3rV 1
    arguments : -N 10000 -3rV 1
    qsort(3)       usec = 2317   call = 0    compare = 64621    copy = 0
    qsort_med3()   usec = 362372 call = 5001 compare = 25024987 copy = 30009
    quick_random() usec = 3584   call = 7226 compare = 129781   copy = 26451
The number of comparisons in qsort_med3() is about **(N^2)/4**. i.e, *O*(*n*^2).  
Note that if pivot is median of **2m-1**(m=1,2,..) elements,
the number of comparisons is about **(N^2)/2m** in the worst case.  

If a pivot is chosen from several elements in **fixed positions**,
it may be possible to make a killer data for the
[worst case](https://en.wikipedia.org/wiki/Sorting_algorithm#Comparison_of_algorithms).

For example,
[QuickX.java](http://algs4.cs.princeton.edu/23quicksort/QuickX.java)
is an optimized version of Quicksort
written in java
by [Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne).
Pivot is median of 3 median of 3.
Positions of 9 elements are almost `leftmost + i*N/8 (i = 0, 1,...,8)`.  

    // use Tukey ninther as partitioning element
    else  {
        int eps = N/8;
        int mid = lo + N/2;
        int m1 = median3(a, lo, lo + eps, lo + eps + eps);
        int m2 = median3(a, mid - eps, mid, mid + eps);
        int m3 = median3(a, hi - eps - eps, hi - eps, hi); 
        int ninther = median3(a, m1, m2, m3);
        exch(a, ninther, lo);
    }
[KillQuickX.pl](https://github.com/leorge/QuickJava/blob/master/KillQuickX.pl)
is a perl script that generates a killer data for QuickX.java.
Largest 4 elements n-3, n-2, n-1, n-4 are stored at lo, lo+eps, hi-eps, hi in an array.
Other elements are less than n-4.
Thus, QuickX chooses n-3 for m1, n-4 for m3, and m2 is less than n-4,
then m3(=n-4) is chosen as a pivot.
As a result,
an array is divided to 3 greater elements(n-1, n-2, n-3) and a pivot(n-4) and others.
Then time complexity is *O*(*n*^2).  

    $ for N in 10000 20000 30000 40000; do
    > ./KillQuickX.pl $N | java -cp :. QuickX 2> tmp$$; done |
    > awk 'NF>1'; head tmp$$
    QuickX sec. = 0.15
    QuickX sec. = 0.439
    QuickX sec. = 0.814
    Exception in thread "main" java.lang.StackOverflowError
            at QuickX.sort(QuickX.java:60)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
            at QuickX.sort(QuickX.java:92)
> head : unix command to output the first part of files

Time complexity is quadratic as exhibited while N < 40000.
If N is 40000 this program is **crashed!**  
QuickX is a bit modified to output elapsed time.
[CrashX.sh](https://github.com/leorge/qmisort/blob/master/CrashX.sh)
is a shell script to download files,
build QuickX and launch it.
Caution : Try it in a temporary directory.  
Behavior of pivot choice can be observed by
[QuickX.pl](https://github.com/leorge/QuickJava/blob/master/QuickX.pl).  

    $ ./KillQuickX.pl 64 | xargs ./QuickX.pl
    pivot 60 is at 63 in (61,..,62,......,63,..,57,52,07,60) N = 64
    pivot 56 is at 59 in (57,..,58,......,59,..,53,49,54,56) N = 60
    pivot 52 is at 55 in (53,..,54,......,55,..,49,45,00,52) N = 56
    pivot 48 is at 51 in (49,..,50,......,51,..,45,37,46,48) N = 52
    pivot 44 is at 47 in (45,..,46,......,47,..,41,37,01,44) N = 48
    pivot 40 is at 43 in (41,..,42,......,43,..,39,37,02,40) N = 44
    pivot 38 is at 39 in (39,..,18,..,38) N = 40
    pivot 36 is at 37 in (37,..,17,..,36) N = 38
    pivot 34 is at 35 in (35,..,16,..,34) N = 36
    pivot 32 is at 33 in (33,..,15,..,32) N = 34
    pivot 30 is at 31 in (31,..,14,..,30) N = 32
    pivot 28 is at 29 in (29,..,13,..,28) N = 30
    pivot 26 is at 27 in (27,..,12,..,26) N = 28
    pivot 24 is at 25 in (25,..,11,..,24) N = 26
    pivot 22 is at 23 in (23,..,10,..,22) N = 24
    pivot 20 is at 21 in (21,..,09,..,20) N = 22
    pivot 18 is at 19 in (19,..,08,..,18) N = 20
    pivot 16 is at 17 in (17,..,07,..,16) N = 18
    pivot 14 is at 15 in (15,..,00,..,14) N = 16
    pivot 12 is at 13 in (13,..,01,..,12) N = 14
    pivot 10 is at 11 in (11,..,02,..,10) N = 12
    pivot 08 is at 9 in (09,..,03,..,08) N = 10
    insertion sort (07 06 05 04 03 02 01 00)
    insertion sort (43 42 41)
    insertion sort (47 46 45)
    insertion sort (51 50 49)
    insertion sort (55 54 53)
    insertion sort (59 58 57)
    insertion sort (63 62 61)
    00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19
    20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39
    40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59
    60 61 62 63
QuickX chooses a pivot from median of first, middle and last elements if N <= 40,
and change algorithm to insertion sort if N <=8.  

Another example,
[dual-pivot quicksort](http://iaroslavski.narod.ru/quicksort/DualPivotQuicksort.pdf)
chooses 2 pivots in 5 elements at 3N/14, 5N/14, 7N/14, 9N/14, 11N/14 in an array.

    $ for N in 10000 20000 30000 40000; do
    > KillDualPivot.pl $N | java SortInt; done 2>&1 | head
    Sort int[10003] = 0.08 sec.
    Sort int[20003] = 0.176 sec.
    Sort int[30003] = 0.257 sec.
    Exception in thread "main" java.lang.StackOverflowError
    	at java.util.DualPivotQuicksort.sort(DualPivotQuicksort.java:386)
    	at java.util.DualPivotQuicksort.sort(DualPivotQuicksort.java:386)
    	at java.util.DualPivotQuicksort.sort(DualPivotQuicksort.java:386)
    	at java.util.DualPivotQuicksort.sort(DualPivotQuicksort.java:386)
    	at java.util.DualPivotQuicksort.sort(DualPivotQuicksort.java:386)
    	at java.util.DualPivotQuicksort.sort(DualPivotQuicksort.java:386)
KillDualPivot.pl is a perl script which generates a killer data
for java.util.Arrays.sort() of primitives in Java 7. 

A pivot should be chosen at random position.  
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)  
[Next] : [Random pivot](https://github.com/leorge/qmisort/wiki/Random-pivot)  
