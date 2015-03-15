Random choice of pivot prevents from worst cases.
On the contrary, choice of pivot from fixed positions have worst cases.　　

Sorted data (0, 1, 2, ..., 9998, 9999) is a worst case
if pivot is the **first** or **last** element.  

    $ N=10000; seq -w 1 $N | Debug/Sort -N $N -flrV 1
    arguments : -N 10000 -flrV 1
    qsort(3)       usec = 2667   call = 0    compare = 64608    copy = 0
    qsort_first()  usec = 817784 call = 9999 compare = 50014998 copy = 0
    qsort_hole()   usec = 647141 call = 9999 compare = 49995000 copy = 19998
    qsort_random() usec = 2674   call = 5801 compare = 129444   copy = 21601
qsort(3) : GNU C library. Merge sort in most cases.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c)
: Pivot is the first element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.pl)
: Pivot is the last element.  
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c)
: Pivot is chosen at random or middle.  
The number of times to compare is about **(N^2)/2**, i.e. *O*(*n*^2).  

Sorted data in reversed order(9999, 9998,..., 2, 1, 0) is also a worst case.

    $ N=10000; seq -w $N -1 1 | Debug/Sort -N $N -flrV 1
    arguments : -N 10000 -flrV 1
    qsort(3)       usec = 4557   call = 0    compare = 69008    copy = 0
    qsort_first()  usec = 811956 call = 9999 compare = 50009998 copy = 15000
    qsort_hole()   usec = 676138 call = 9999 compare = 49995000 copy = 24998
    qsort_random() usec = 1464   call = 6415 compare = 127098   copy = 35047

[middle.pl](https://github.com/leorge/qmisort/blob/master/middle.pl)
generates a killer data if a pivot is the **middle** element.  
(2, 5002, 4, 7502, 6, ..., 4998, 7500, 5000, 9376, 1, 3, 5, 7, ... , 9995, 9997, 9999)  

    $ N=10000; src/middle.pl $N | Debug/Sort -N $N -drV 1
    arguments : -N 10000 -drV 1
    qsort(3)       usec = 3372   call = 0    compare = 95808    copy = 0
    qsort_middle() usec = 784048 call = 9999 compare = 49995000 copy = 29997
    qsort_random() usec = 3316   call = 6649 compare = 172283   copy = 54015
[qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Pivot is a middle element.  

(n-1, 0, 1, 2,..., n-2) is a killer data
if a pivot is the **Median of first, middle and last** elements.  

    $ N=10000; src/median3.awk $N | Debug/Sort -N $N -3rV 1
    arguments : -N 10000 -3rV 1
    qsort(3)       usec = 2328   call = 0    compare = 74594    copy = 0
    qsort_med3()   usec = 370688 call = 5000 compare = 25020001 copy = 29997
    qsort_random() usec = 2990   call = 6666 compare = 126237   copy = 29198
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Pivot is median of first, middle and last elements.  
[median3.awk](https://github.com/leorge/qmisort/blob/master/median3.awk) :
Generate a killer data for median-of-3.  
The number of times to compare is about **(N^2)/4**.  

(1, 2, 3,..., 9998, 9999, 0) is also a worst data for median-of 3.  

    $ (seq -w 1 9999; echo 0000) | Debug/Sort -N 10000 -3rV 1
    arguments : -N 10000 -3rV 1
    qsort(3)       usec = 1849   call = 0    compare = 64621    copy = 0
    qsort_med3()   usec = 369056 call = 5001 compare = 25024992 copy = 30009
    qsort_random() usec = 2960   call = 7163 compare = 128848   copy = 26326
[QuickX.java](http://algs4.cs.princeton.edu/23quicksort/QuickX.java)
is an **optimized version of Quicksort**
written in java
by [Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne).  
The following code choose a pivot from elements at **fixed positions** while N > 40.  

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
[KillerQuickX.pl](https://github.com/leorge/QuickJava/blob/master/KillQuickX.pl)
is a perl script that generate a killer data for QuickX.java.
Largest 4 elements n-3, n-2, n-1, n-4 are put at lo, lo+eps, hi-eps, hi in an array.
Thus, QuickX choose n-3 as m1, n-4 as m3, and m2 is less than n-4,
then m3(=n-4) is chosen as ninther.
As a result,
an array is divided to 3 greater elements(n-1, n-2, n-3) and a pivot(n-4) and others.
This input makes space complexity in stack to *O*(*n*)
and time complexity to *O*(*n*^2).  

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
Time complexity is exhibited as quadratic while N < 40000.
If N is 40000 this program is **crashed!**  
QuickX is modified to output elapsed time.
[CrashX.sh](https://github.com/leorge/qmisort/blob/master/CrashX.sh)
is a shell script to download files and crash QuickX.java.    
Behavior of pivot choosing can be observed by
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
and changes algorithm to insertion sort if N <=8.  

I guess that randomize function is necessary to choose a pivot.  

Valley data (n-1, n-3, n-5,..., 3, 1, 0, 2, 4,..., n-4, n-2)
is worse than random data for most of Quicksort algorithm.  

    $ src/valley.awk 16 | xargs echo
    15 13 11 09 07 05 03 01 00 02 04 06 08 10 12 14
    $ N=10000; src/valley.awk $N | Debug/Sort -N $N -fd3lrV 1
    arguments : -N 10000 -fd3lrV 1
    qsort(3)       usec = 2415   call = 0    compare = 71807    copy = 0
    qsort_first()  usec = 7880   call = 6720 compare = 380894   copy = 93984
    qsort_middle() usec = 534826 call = 6667 compare = 25028318 copy = 12534996
    qsort_med3()   usec = 6945   call = 6512 compare = 343999   copy = 107382
    qsort_hole()   usec = 6567   call = 6649 compare = 403154   copy = 67196
    qsort_random() usec = 10656  call = 6037 compare = 633094   copy = 63439
[valley.awk](https://github.com/leorge/qmisort/blob/master/valley.awk) :
awk script to generate a valley data.  
qsort_middle() is the slowest.  
Compare this to random data.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -fd3lrV 1
    arguments : -N 10000 -fd3lrV 1
    qsort(3)       usec = 4361 call = 0    compare = 120416 copy = 0
    qsort_first()  usec = 4632 call = 6444 compare = 169152 copy = 93198
    qsort_middle() usec = 7185 call = 6742 compare = 174928 copy = 250290
    qsort_med3()   usec = 5143 call = 6366 compare = 162712 copy = 111099
    qsort_hole()   usec = 2780 call = 6930 compare = 151367 copy = 65206
    qsort_random() usec = 4685 call = 6296 compare = 158541 copy = 71687
Comparisons is increased in valley data.
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  