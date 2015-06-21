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
Pivot is a **random** element while N > 1. Thus, not hybrid.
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
The option of hybrid_array() is same to above.  

The fastest function is qsort_hole() that do nothing to choose a pivot.
hybrid_array() is slower because that calculate a position of pivot in every recursive call.  
Among conventional quick sort,
qsort_first() is faster than qsort_middle(),
because qsort_first() is the simplest like qsort_hole().
qsort_med3() is faster than qsort_first() when N is large.



Except an issue of many repeated elements,
random choice of pivot prevents from most worst cases.
On the contrary, choice of pivot from fixed positions have worst cases.　　

Sorted data (0, 1, 2, ..., 9998, 9999) is a worst case
if a pivot is the **first** or **last** element as described in the previous page.  
Sorted data in reversed order(9999, 9998,..., 2, 1, 0) is also a worst case.

    $ seq -w 9999 -1 0 | Debug/Sort -N 10000 -fhaV r -L 1 -D 1
    arguments : -N 10000 -fhaV r -L 1 -D 1
    qsort(3)       usec = 1654   call = 0    compare = 69008    copy = 0
    qsort_first()  usec = 744134 call = 9999 compare = 50009998 copy = 15000
    qsort_hole()   usec = 649925 call = 9999 compare = 49995000 copy = 24998
    hybrid_array() usec = 2939   call = 6673 compare = 132240   copy = 35220
Comparisons of qsort_first() and qsort_hole() is about **(N^2)/2**, i.e. *O*(*n*^2).  

[middle.pl](https://github.com/leorge/qmisort/blob/master/middle.pl)
generates a killer data if a pivot is the **middle** element.  
(2, 5002, 4, 7502, 6, ..., 4998, 7500, 5000, 9376, 1, 3, 5, 7, ... , 9995, 9997, 9999)  

    $ N=10000; src/middle.pl $N | Debug/Sort -N $N -daV r -L 1 -D 1
    arguments : -N 10000 -daV r -L 1 -D 1
    qsort(3)       usec = 2631    call = 0    compare = 95808     copy = 0
    qsort_middle() usec = 849399  call = 9999 compare = 50014998  copy = 29997
    hybrid_array() usec = 3058    call = 6323 compare = 134184    copy = 55503
[qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Conventional Quicksort.
Pivot is a middle element.  

[median3.awk](https://github.com/leorge/qmisort/blob/master/median3.awk)
generates a killer data for **Median of the first, middle and last** elements.  
(1, 2,..., n-2, n-1, 0)  

    $ N=10000; src/median3.awk $N | Debug/Sort -N $N -3aV r -L 1 -D 1
    arguments : -N 10000 -3aV r -L 1 -D 1
    qsort(3)       usec = 1939    call = 0    compare = 74594     copy = 0
    qsort_med3()   usec = 368958  call = 5001 compare = 25024987  copy = 30009
    hybrid_array() usec = 1411    call = 6745 compare = 115953    copy = 23489
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Conventional Quicksort.
Pivot is median of first, middle and last elements.  

Comparisons in qsort_med3() is about **(N^2)/4**. i.e, *O*(*n*^2).   
Note that if pivot is median of **2m-1** elements,
comparisons is about **(N^2)/2m**.  
The following case is m=5.  

[QuickX.java](http://algs4.cs.princeton.edu/23quicksort/QuickX.java)
is an optimized version of Quicksort
written in java
by [Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne).  
The following code chooses a pivot from **9** elements at fixed positions while N > 40;
positions are almost `leftmost + i*N/8 (i = 0, 1,...,8)`.  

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
is a perl script that generates a killer data for QuickX.java.
Largest 4 elements n-3, n-2, n-1, n-4 are put at lo, lo+eps, hi-eps, hi in an array.
Thus, QuickX chooses n-3 as m1, n-4 as m3, and m2 is less than n-4,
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
and change algorithm to insertion sort if N <=8.  

<!--
Valley data (n-1, n-3, n-5,..., 3, 1, 0, 2, 4,..., n-4, n-2)
is worse than random data for most of Quicksort algorithm.  

    $ src/valley.awk 16 | xargs echo
    15 13 11 09 07 05 03 01 00 02 04 06 08 10 12 14
    $ N=10000; src/valley.awk $N | Debug/Sort -N $N -fd3haV r -L 1 -D 1
    arguments : -N 10000 -fd3haV r -L 1 -D 1
    qsort(3)       usec = 2701  call = 0    compare = 71807   copy = 0
    qsort_first()  usec = 7779  call = 6720 compare = 380894  copy = 93984
    qsort_middle() usec = 30564 call = 5696 compare = 1973602 copy = 79428
    qsort_med3()   usec = 7828  call = 6511 compare = 343974  copy = 107412
    qsort_hole()   usec = 6885  call = 6649 compare = 403154  copy = 67196
    hybrid_array() usec = 3343  call = 6585 compare = 138537  copy = 80416
[valley.awk](https://github.com/leorge/qmisort/blob/master/valley.awk) :
awk script to generate a valley data.  

Especially, qsort_middle() is the slowest.  
Comparisons of qsort_first(), qsort_middle(), qsort_med3() and qsort_hole()
for valley data are much more than that for random data below.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -fd3haV r -L 1 -D 1
    arguments : -N 10000 -fd3haV r -L 1 -D 1
    qsort(3)       usec = 4081 call = 0    compare = 120367 copy = 0
    qsort_first()  usec = 4760 call = 6483 compare = 165838 copy = 92973
    qsort_middle() usec = 4733 call = 6351 compare = 161957 copy = 111441
    qsort_med3()   usec = 4267 call = 6348 compare = 148299 copy = 112683
    qsort_hole()   usec = 3719 call = 6948 compare = 161087 copy = 64932
    hybrid_array() usec = 3902 call = 6316 compare = 146460 copy = 72778
-->
A random number is necessary but insufficient to choose a secure pivot.  
If one element is chosen as a pivot at random,
sorted data is sometimes worst data.
Because if a random number is **p** in [0.0, 1.0),
the first element is chosen if N is less than 1/p when p\<0.5,
the last element is chosen if N is less than 1/(1-p) when p>0.5.
For example,
if p=0.01 or 0.09 and N<100 then the first or last element is chosen and becomes a pivot.
This is not a rare case.

The following test gets the comparisons with sorted **N** data **N times**.

    $ N=10000; src/sorted.awk $N > data    # output 0000 to 9999
    $ Debug/Sort -N $N -R $N -aV r -r 1 -L 1 -D 1 data > depth1
-R $N repeat test N times  
-V r chooses an element as a pivot at random.  
-r 1 generates a random number once (until depth of recursive call is 1).  
-L 1 while N>1: entire quick sort  
Data is [here](https://github.com/leorge/qmisort/wiki/text/depth1)  

    $ head -5 depth1
    arguments : -N 10000 -R 10000 -aV r -r 1 -L 1 -D 1 data
    qsort(3)       usec = 1503   call = 0    compare = 64608    copy = 0
    hybrid_array() usec = 3375   call = 6317 compare = 128460   copy = 22633
    hybrid_array() usec = 2997   call = 7075 compare = 158515   copy = 24149
    hybrid_array() usec = 2496   call = 5658 compare = 120237   copy = 22632
    $ # Get max. comparisons
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    29205092 31951132 40756930 41044030 44806950 49995000 49995000
49995000 comparisons means that the random numbers less than 1/N (=0.0001) are encountered twice.

    $ Debug/Sort -N $N -hD 1 data
    arguments : -N 10000 -hD 1
    qsort(3)     usec = 1967   call = 0    compare = 64608    copy = 0
    qsort_hole() usec = 693923 call = 9999 compare = 49995000 copy = 19998
Pivot of qsort_hole() is the last element,
and compares 49995000 times in sorted data as above.

The reason is AND of below.  

1. A random number is reused.
1. One element is chosen as a pivot.

Therefore, there is 2 way to solve this problem.
One is to generate a random number in every choice of pivot,
and another way is to choose from plural elements.

    $ # generate random number in every choice 
    $ Debug/Sort -N $N -R $N -aV r -r $N -L 1 -D 1 data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    186219 186444 187286 190944 191663 196105 196598
-r $N generates random numbers until depth of recursive call is $N.
$N is unreachable.  

It is impossible to generate a intentional data to make the worst case,
because the probability of the worst case for random data is 1/N!.
However, random function may be expensive.

    $ # choose a pivot from plural elements
    $ Debug/Sort -N $N -R $N -aV 3 -r 1 -L 1 -D 1 data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    139162 139162 139166 139166 139166 139166 139166
-V 3 chooses a median of random 3 elements.
The first element is at p\*(N/3) in the list,
here p is a random number [0,1).
Distances between elements are N/3.

If a random number is reused,
it is possible to generate a intentional data to make the worst case by a program.
The program supposes a certain random number such as 0.0 or 0.5,
and generates data closely like a script KillerQuickX.pl.
The probability to match the supposed random number and actual random number is 3/N.
3/N may not be small.
However,
if random numbers are generated until several depth of recursive call,
the probability becomes almost 0.
When depth is 3, the probability is (3/N)\*(3/(N-2))\*(3/(N-4)) ~ 27/N^3,
because median-of-3 reduce 2 elements in the worst division.

Both methods are secure.
The difference of 2 methods is the number of elements to choose a pivot,
and depth of recursive call.
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  
[Next] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
