Time complexity of both qsort_first() and qsort_hole() are quadratic for sorted data.
Because every partition is divided into a last/first element and others.
Thus number of elements decreases by one such as n-1, n-2, n-3....
Thus, amount of comparisons is about (N^2)/2 times.
This is represented to *O*(*n*^2) in
[big O notation](https://en.wikipedia.org/wiki/Big_O_notation).

    $ src/sorted.awk 12 | xargs echo   # output sample
    00 01 02 03 04 05 06 07 08 09 10 11
    $ for N in 1000 2000 3000; do src/sorted.awk $N |
    > Debug/Sort -N $N -fhV 1; done
    arguments : -N 1000 -fhV 1
    qsort(3)      usec = 262   call = 0    compare = 4932    copy = 0
    qsort_first() usec = 7730  call = 999  compare = 501498  copy = 0
    qsort_hole()  usec = 7697  call = 999  compare = 499500  copy = 1998
    arguments : -N 2000 -fhV 1
    qsort(3)      usec = 248   call = 0    compare = 10864   copy = 0
    qsort_first() usec = 43514 call = 1999 compare = 2002998 copy = 0
    qsort_hole()  usec = 37155 call = 1999 compare = 1999000 copy = 3998
    arguments : -N 3000 -fhV 1
    qsort(3)      usec = 1276  call = 0    compare = 16828   copy = 0
    qsort_first() usec = 72553 call = 2999 compare = 4504498 copy = 0
    qsort_hole()  usec = 60178 call = 2999 compare = 4498500 copy = 5998
[sorted.awk](https://github.com/leorge/qmisort/blob/master/sorted.awk) : 
print a sequence of numbers (0..$N-1).  
<!-- Comparisons of qsort_hole() is (N-1)+(N-2)+...+1=N(N-1)/2.  
Comparisons of qsort_first() is (N+1)+N+(N-1)+...+3=(N+2)(N+1)/2-2-1.  -->

Choice of another element as a pivot solve the issue.
For example, middle, median-of-3, random etc.  

    $ N=3000; src/sorted.awk $N | Debug/Sort -N $N -fdchrV 1
    arguments : -N 3000 -fdchrV 1
    qsort(3)       usec = 470   call = 0    compare = 16828   copy = 0
    qsort_first()  usec = 73166 call = 2999 compare = 4504498 copy = 0
    qsort_middle() usec = 659   call = 1976 compare = 31916   copy = 11856
    qsort_med3()   usec = 749   call = 1976 compare = 33449   copy = 11856
    qsort_hole()   usec = 61999 call = 2999 compare = 4498500 copy = 5998
    qsort_random() usec = 643   call = 1810 compare = 31950   copy = 6619
[qsort_middle](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Conventional Quicksort with swaps called by **-d** option.
Pivot is the middle element.  
[qsort_med3](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Conventional Quicksort with swaps called by **-c** option.
Pivot is median of the first, middle and last elements.  

Comparisons are reduced in qsort_middle(), qsort_med3() and qsort_random().

However, qsort_middle() has a weak point.
[middle.pl](https://github.com/leorge/qmisort/blob/master/middle.pl)
generates a killer data for it.  
(1, 5001, 3, 7501, 5, ..., 4997, 7499, 4999, 9375, 0, 2, 4, 6, ... , 9994, 9996, 9998)  

    $ N=10000; src/middle.pl $N | Debug/Sort -N $N -drV 1
    arguments : -N 10000 -drV 1
    qsort(3)       usec = 3523   call = 0    compare = 95808    copy = 0
    qsort_middle() usec = 822688 call = 9999 compare = 50014998 copy = 29997
    qsort_random() usec = 3287   call = 6577 compare = 138535   copy = 49709

qsort_med3() has also a weak point.
[median3.awk](https://github.com/leorge/qmisort/blob/master/median3.awk)
generates a killer data for it.  
(1, 2,..., n-2, n-1, 0)  

    $ N=10000; src/median3.awk $N | Debug/Sort -N $N -crV 1
    arguments : -N 10000 -crV 1
    qsort(3)       usec = 2317   call = 0    compare = 64621    copy = 0
    qsort_med3()   usec = 362372 call = 5001 compare = 25024987 copy = 30009
    qsort_random() usec = 3584   call = 7226 compare = 129781   copy = 26451
Comparisons in qsort_med3() is about **(N^2)/4**. i.e, *O*(*n*^2).  
Note that if pivot is median of **2m-1**(m=1,2,..) elements,
comparisons is about **(N^2)/2m** in the worst case.  

If the elements are at the fixed positions,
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
Thus, QuickX chooses n-3 as m1, n-4 as m3, and m2 is less than n-4,
then m3(=n-4) is chosen as a pivot.
As a result,
an array is divided to 3 greater elements(n-1, n-2, n-3) and a pivot(n-4) and others.
Therefore, time complexity is *O*(*n*^2).  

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
head : unix command to output the first part of files

Time complexity is quadratic as exhibited while N < 40000.
If N is 40000 this program is **crashed!**  
QuickX is modified to output elapsed time.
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
          :
          :
<!--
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
and change algorithm to insertion sort if N <=8.  -->

Valley data (n-1, n-3, n-5,..., 3, 1, 0, 2, 4,..., n-4, n-2)
is worse than random data for most of Quicksort algorithm.  

    $ src/valley.awk 16 | xargs echo
    15 13 11 09 07 05 03 01 00 02 04 06 08 10 12 14
    $ N=10000; src/valley.awk $N | Debug/Sort -N $N -fdcharV 1
    arguments : -N 10000 -fdchrV 1
    qsort(3)       usec = 1828  call = 0    compare = 71807   copy = 0
    qsort_first()  usec = 7175  call = 6720 compare = 380894  copy = 93984
    qsort_middle() usec = 30031 call = 5696 compare = 1973602 copy = 79428
    qsort_med3()   usec = 6740  call = 6511 compare = 343974  copy = 107412
    qsort_hole()   usec = 8348  call = 6649 compare = 403154  copy = 67196
    qsort_random() usec = 51247 call = 6033 compare = 2990314 copy = 59067
[valley.awk](https://github.com/leorge/qmisort/blob/master/valley.awk) :
awk script to generate a valley data.  

Especially, qsort_middle() is the slowest.  
Comparisons of qsort_first(), qsort_middle(), qsort_med3() and qsort_hole()
for valley data are much more than that for random data below.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -fdchrV 1
    arguments : -N 10000 -fdchrV 1
    qsort(3)       usec = 10792 call = 0    compare = 120451 copy = 0
    qsort_first()  usec = 4388  call = 6466 compare = 160602 copy = 93906
    qsort_middle() usec = 3232  call = 6350 compare = 157338 copy = 113343
    qsort_med3()   usec = 3668  call = 6342 compare = 153781 copy = 112047
    qsort_hole()   usec = 4058  call = 6937 compare = 168804 copy = 63851
    qsort_random() usec = 4223  call = 6322 compare = 174834 copy = 72013

**A pivot should be chosen at random position**.  
When a single element is chosen as a pivot,
reuse of the random number is not secure.
Because when a random number is **p** in [0.0, 1.0),
the first element is chosen if N is less than 1/p when p\<0.5,
the last element is chosen if N is less than 1/(1-p) when p>0.5 in sorted data.
For example,
if p<=0.01 or p>=0.09 and N<100 then the first or last element is chosen as a pivot.
This is not a rare case.

The following test reuses a random number and repeats N times with sorted data.

    $ N=10000; src/sorted.awk $N > sorted    # output 0000 to 9999
    $ Debug/Sort -N $N -R $N -ruD 1 -V 1 sorted > depth1
    $ head -5 depth1
    arguments : -N 10000 -R 10000 -ruD 1 -V 1 sorted
    qsort(3)       usec = 1558 call = 0    compare = 64608  copy = 0
    qsort_random() usec = 3437 call = 7426 compare = 221247 copy = 24851
    qsort_random() usec = 2236 call = 6032 compare = 116425 copy = 24128
    qsort_random() usec = 3472 call = 7063 compare = 162432 copy = 24125
    $ # Get max. comparisons
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    23088630 25933802 26965166 28006838 34988760 39988512 49995000
-u : reuse random number in DEBUG build program.  
tail : unix command to output the last part of files  
depth1 is [here](https://github.com/leorge/qmisort/wiki/text/depth1).  

49995000 comparisons means that the random numbers less than 1/N (=0.0001) are generated.
The simplest solution is to reset the random number to 0.5.

    $ Debug/Sort -N $N -R $N -rD 1 -V 1 sorted |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    123604 123604 123617 123617 123617 123617 123617
There is no worst case because **-u** option is not used.  
However, depth 1 by **-D 1** option is not enough.
For example, [hole_middle.pl](https://github.com/leorge/qmisort/blob/master/hole_middle.pl)
generates killer data if a pivot is the middle element in hole scheme.  

    $ src/hole_middle.pl 12 | xargs echo
    00 02 04 06 08 10 11 03 07 01 09 05
    $ N=1000; src/hole_middle.pl $N > data  # generate a data
    $ for D in `seq 0 7`; do Debug/Sort -N $N -rD $D -V 1 -R $N data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done
    499500 499500 499500 499500 499500 499500 499500
    465484 465484 465484 465484 482231 499500 499500
    302421 313564 315447 334787 337802 375930 407407
    111417 130156 151915 156321 158254 170149 187880
    12647 12991 13167 14803 21082 46328 57805
    12583 12608 12666 12671 12865 13014 13888
    12507 12641 12651 12653 12967 13088 13391
    12323 12327 12501 12605 12670 12674 12959
Depth of the first output line is zero.
In this case, a random number is not used to choose a pivot,
thus the largest element at the middle is chosen in every time.

The following case is valley data.

    $ N=1000; src/valley.awk $N > data  # generate a data
    $ for D in `seq 0 7`; do Debug/Sort -N $N -rD $D -V 1 -R $N data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done
    40149 40149 40149 40149 40149 40149 40149
    80653 80653 80653 80774 83203 84092 84092
    117388 119709 119788 121057 121064 126856 129437
    81563 81994 83027 83167 89024 98954 99545
    51346 52480 52571 53032 55339 65062 68044
    36710 37027 38819 39147 39807 53018 73494
    26551 26584 27249 27429 33745 38311 39923
    22881 22897 23002 23352 24170 24957 25488
I guess that the depth 5 is enough.  

Choice of pivot from median of random elements is more secure and more efficient.

    $ for D in `seq 0 7`; do Debug/Sort -N $N -3D $D -V 1 -R $N data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done | code
    9232 9232 9232 9232 9232 9232 9232
    9561 9561 9570 9570 9624 9625 9625
    9982 10011 10042 10043 10170 10183 10270
    9822 9865 9918 9983 10050 10150 10504
    9871 9882 9920 9939 9950 10011 10134
    9879 9879 9881 9975 10011 10229 10298
    9903 9909 9911 9933 9964 10011 10169
    9886 9898 9932 9970 9997 10034 10058
-3 : median of random 3 elements.
The first element is in the first block; size is N/3.
Distances between elements are also N/3.  
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)  
[Next] : [Indirect sorting](https://github.com/leorge/qmisort/wiki/Indirect-sorting)  