There are many malicious data sequence that make time
[complexity](https://en.wikipedia.org/wiki/Best,_worst_and_average_case)
of [quicksort](https://en.wikipedia.org/wiki/Quicksort) quadratic.
If the first/last element is chosen as a pivot,
sorted data or in reverse order make time complexity quadratic,
because the largest or least element is chosen as a pivot every time,
and every partition is divided into the last/first element and others.
Thus the number of elements are decreased by one such as n-1, n-2, n-3, ..., 1.
Therefore, amount of comparisons is about (N^2)/2 times.
Quadratic time complexity is represented as *O*(*n*^2) in
[big O notation](https://en.wikipedia.org/wiki/Big_O_notation).

    $ src/sorted.awk 12 | xargs echo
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
Print a sequence of numbers [0, N).  
[qsort(3)](http://man7.org/linux/man-pages/man3/qsort.3.html) : 
[GNU C library](https://en.wikipedia.org/wiki/GNU_C_Library).
Ver.2.19.
Calls and copies are uncountable.  
Section number 3 enclosed in parentheses means Library calls.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) :
The simplest conventional quicksort using swaps called by **-f** option.  
[quick_hole()](https://github.com/leorge/qmisort/blob/master/quick_hole.c) :
The simplest new quicksort called by **-h** option.  
-V 1 : Tracing level in Debug build program.  
[reverse.awk](https://github.com/leorge/qmisort/blob/master/reverse.awk) : 
Print a sequence of numbers in reverse order ($N..0].  

The number of comparisons in quick_hole() is exactly (N-1)+(N-2)+...+1=N(N-1)/2.  
<!-- Comparisons of qsort_first() is (N+1)+N+(N-1)+...+3=(N+2)(N+1)/2-2-1. -->

Choice of another element resolves the issue.
For example, middle, median-of-3, random etc.  

    $ N=3000; src/sorted.awk $N | Debug/Sort -N $N -fd3hrP $N -V 1
    arguments : -N 3000 -fd3hrV 1
    qsort(3)       usec = 1390  call = 0    compare = 16828   copy = 0
    qsort_first()  usec = 69254 call = 2999 compare = 4504498 copy = 0
    qsort_middle() usec = 651   call = 1976 compare = 31916   copy = 11856
    qsort_med3()   usec = 617   call = 1976 compare = 32681   copy = 11856
    quick_hole()   usec = 57965 call = 2999 compare = 4498500 copy = 5998
    quick_random() usec = 631   call = 1857 compare = 32665   copy = 6713
> [qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Conventional quicksort using swaps called by **-d** option.
Pivot is the middle element.  
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Conventional quicksort using swaps called by **-3** option.
Pivot is the median of the first, middle and last elements.  

The number of comparisons are reduced in qsort_middle(), qsort_med3() and quick_random().

However, qsort_middle() has a weak point.
[middle.pl](https://github.com/leorge/qmisort/blob/master/middle.pl)
generates a killer data for it.  
(1, 5001, 3, 7501, 5, ..., 4997, 7499, 4999, 9375, 0, 2, 4, 6, ... , 9994, 9996, 9998)  

    $ src/middle.pl 12 | xargs echo
    01 07 03 11 05 09 00 02 04 06 08 10
    $ N=10000; src/middle.pl $N | Debug/Sort -N $N -dhrP $N -V 1
    arguments : -N 10000 -dhrP 10000 -V 1
    qsort(3)       usec = 3511    call = 0    compare = 95808         copy = 0
    qsort_middle() usec = 811314  call = 9999 compare = 50014998      copy = 29997
    quick_hole()   usec = 101730  call = 7446 compare = 6870848       copy = 31183
    quick_random() usec = 6087    call = 6569 compare = 301262        copy = 53326

Also qsort_med3() has a weak point.
[median3.awk](https://github.com/leorge/qmisort/blob/master/median3.awk)
generates a killer data for it.  
(1, 2,..., n-2, n-1, 0)  

    $ src/median3.awk 12 | xargs echo
    01 02 03 04 05 06 07 08 09 10 11 00
    $ N=10000; src/median3.awk $N | Debug/Sort -N $N -3hrP $N -l 1 -V 1
    arguments : -N 10000 -3hrP 10000 -l 1 -V 1
    qsort(3)       usec = 1773   call = 0    compare = 64621    copy = 0
    qsort_med3()   usec = 348279 call = 5000 compare = 25025000 copy = 29997
    quick_hole()   usec = 677237 call = 9999 compare = 49995000 copy = 29997
    quick_random() usec = 2349   call = 7190 compare = 118094   copy = 26380
In qsort_med3(), the number of comparisons is about **(N^2)/4**. i.e, *O*(*n*^2).  
Note that if pivot is the median of **2m-1**(m=1,2,..) elements,
the number of comparisons is about **(N^2)/2m** in the worst case.  
This data sequence is the worst case for quick_hole().

Valley data (n-1, n-3, n-5,..., 3, 1, 0, 2, 4,..., n-4, n-2)
is inefficient for most quicksort algorithms.

    $ src/valley.awk 16 | xargs echo   # sample
    15 13 11 09 07 05 03 01 00 02 04 06 08 10 12 14
    $ N=10000; src/valley.awk $N | Debug/Sort -N $N -fd3hrP $N -D $N -V 1
    arguments : -N 10000 -fd3hrP 10000 -D 10000 -V 1
    qsort(3)       usec = 1904  call = 0    compare = 71807   copy = 0
    qsort_first()  usec = 8795  call = 6720 compare = 380894  copy = 93984
    qsort_middle() usec = 31194 call = 5696 compare = 1973602 copy = 79428
    qsort_med3()   usec = 6974  call = 5679 compare = 350823  copy = 105936
    quick_hole()   usec = 6792  call = 6649 compare = 403154  copy = 67196
    quick_random() usec = 3743  call = 6663 compare = 148604  copy = 75431
    $ N=10000; src/random.awk $N | Debug/Sort -N $N -d -V 1 # Compare to above.
    arguments : -N 10000 -d -V 1
    qsort(3)       usec = 3994 call = 0    compare = 120424 copy = 0
    qsort_middle() usec = 4993 call = 6387 compare = 167942 copy = 111690
> [valley.awk](https://github.com/leorge/qmisort/blob/master/valley.awk) :
Awk script to generate a valley data.  

The number of comparisons is increased without quick_random().

If a pivot is chosen from several elements in **fixed positions**,
it may be possible to make a killer data to generate the worst data sequence.

For example,
[QuickX.java](http://algs4.cs.princeton.edu/23quicksort/QuickX.java)
is an optimized version of quicksort
written in java
by [Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne).
Pivot is the
[pseudomedian of nine](https://en.wikipedia.org/wiki/Quicksort#History);
the median of three median-of-3.
Positions are almost `leftmost + i*N/8 (i = 0, 1,...,8)`.  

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
is a perl script which
[generates a killer data](https://github.com/leorge/QuickX)
for QuickX.java.

Another example,
[dual-pivot Quicksort](http://codeblab.com/wp-content/uploads/2009/09/DualPivotQuicksort.pdf)
chooses 2 pivots from 5 elements at 3N/14, 5N/14, 7N/14, 9N/14, 11N/14 in an array.
Nevertheless, a perl script KillDualPivot.pl makes a malicious data sequence as below.

    $ for N in 10000 20000 40000 80000; do KillDualPivot.pl $N |
    > Debug/Sort -N 99999 -jV 1; done 
    arguments : -N 99999 -jV 1 
    qsort(3)     usec = 5918    call = 0     compare = 105819    copy = 0 
    dual_pivot() usec = 453095  call = 7370  compare = 12200255  copy = 18254102 
    arguments : -N 99999 -jV 1 
    qsort(3)     usec = 7609    call = 0     compare = 227603    copy = 0 
    dual_pivot() usec = 1720286 call = 14870 compare = 49397755  copy = 74004102 
    arguments : -N 99999 -jV 1 
    qsort(3)     usec = 23531   call = 0     compare = 486702    copy = 0 
    dual_pivot() usec = 6935722 call = 29870 compare = 198792755 copy = 298004102 
    arguments : -N 99999 -jV 1 
    qsort(3)     usec = 38958   call = 0     compare = 1035696   copy = 0 
    Segmentation fault (core dumped)

> KillDualPivot.pl is a perl script which generates a killer data
for java.util.Arrays.sort() which sorts primitives in Java 7.  
[dual_pivot()](https://github.com/leorge/qmisort/blob/master/dual_pivot.c) :
[dual pivot quicksort](http://grepcode.com/file/repository.grepcode.com/java/root/jdk/openjdk/7-b147/java/util/DualPivotQuicksort.java)
called by **-j** opiton.



The number of calls in dual_pivot() are quadratic about (N^2)/8, and encounters stack-overflow if N is large.

A pivot should be chosen from random position.  