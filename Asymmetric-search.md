An issue of 
[many repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
in input data can't be solved by the choice of pivot.  
Repeated [**same** data](https://github.com/leorge/qmisort/blob/master/nnnn.awk) is one of them.
[3-way partitioning](http://algs4.cs.princeton.edu/23quicksort/Quick3way.java.html)
is a solution that divides a partition to 3 partitions;
less than, equal to, and greater than to the pivot.
However,
**watching continuous equal elements** to exclude from partitioning
is enough to avoid quadratic.  
The following code is new pseudo code.

    Quicksort(a[], lo, hi)
        IF lo < hi
            p, q = Partition(a, lo, hi) // multiple-return
            Quicksort(a, lo, p - 1)
            Quicksort(a, q + 1, hi)

    Partition(a[], lo, hi)
        hole = ChoosePivot(a, lo, hi)
        pivot = a[hole]
        a[hole] = a[hi]
        hole = hi--
        eq = -1           // new variable
        WHILE lo < hole
            IF a[lo] >= pivot
                a[hole] = a[lo]
                hole = lo
                WHILE hi > hole
                    IF a[hi] < pivot
                        a[hole] = a[hi]
                        hole = hi
                        eq = -1
                    ELSE IF a[hi] > pivot
                        eq = -1
                    ELSE IF eq < 0  // first position of equal element
                        eq = hi
                    hi--
            lo++
        a[hole] = pivot
        RETURN hole, eq < 0 ? hole : eq
For same data, outer loop stops at first element, thus a hole becomes left-end.
In inner loop, eq becomes right-end, and hi reaches to the hole.
Thus, Partition() returns left-end and right-end.

    $ N=10000; src/nnnn.awk $N | Debug/Sort -N $N -haV r -L 1 -D 1
    arguments : -N 10000 -haV r -L 1 -D 1
    qsort(3)       usec = 1788    call = 0    compare = 64608     copy = 0
    qsort_hole()   usec = 706891  call = 9999 compare = 49995000  copy = 19998
    hybrid_array() usec = 234     call = 1    compare = 9999      copy = 4
Calls in hybrid_array() is really **1**.  

Note that outer loop searches a greater or equal element,
and inner loop searches a lesser element.
This **asymmetric** search in nested loop solves an issue of zigzag data.
Asymmetric search divides an array to 3 partitions;
less, equal, and greater **or equal** elements.  

For [zigzag](https://github.com/leorge/qmisort/blob/master/n1n1.awk) data
(n, 1, n, 1, ..., n, 1) :  

    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -hrV 1
    arguments : -N 10000 -hrV 1
    qsort(3)       usec = 5851   call = 0    compare = 96164    copy = 0
    qsort_hole()   usec = 549617 call = 7500 compare = 37502499 copy = 17500
    qsort_random() usec = 389    call = 3    compare = 19996    copy = 5012
When a pivot is n, most of 1 and n are exchanged,
and the partition is divided to (1,1,...,1) and (n,n,...,n).
So, calls in qsort_random() is at least 3.  

    $ for i in `seq 1 20`; do N=100; src/n1n1.awk $N | Debug/Sort -N $N -B -5 -rV 1
    > sleep 1; done | awk '/random/ {print $7}' | xargs echo
    5 3 4 3 3 4 5 6 3 3 5 5 5 9 3 7 4 5 4 3
**Asymmetric search with excluding continuous equal elements** solves repeated a several elements.  

For [half & half](https://github.com/leorge/qmisort/blob/master/nn11.awk) data 
(n,.., n, 1,.., 1) :  

    $ N=10000; src/nn11.awk $N | Debug/Sort -N $N -hrV 1
    arguments : -N 10000 -hrV 1
    qsort(3)       usec = 2423   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 694327 call = 9999 compare = 49995000 copy = 24998
    qsort_random() usec = 533    call = 3    compare = 19996    copy = 10009
For shuffled half & half data :  

    $ N=10000; src/nn11.awk $N | shuf | Debug/Sort -N $N -hrV 1
    arguments : -N 10000 -hrV 1
    qsort(3)       usec = 3633   call = 0    compare = 94818    copy = 0
    qsort_hole()   usec = 557737 call = 8744 compare = 37474224 copy = 20000
    qsort_random() usec = 1393   call = 6    compare = 49966    copy = 5041
shuf : linux command to generate random permutations  

For shuffled 3 data :  

    $ N=10000; for i in `seq 1 $N`; do echo 11111; echo 55555; echo 99999;
    > done | shuf | Debug/Sort -N $N -hrV 1
    arguments : -N 10000 -hrV 1
    qsort(3)       usec = 3282   call = 0    compare = 104204   copy = 0
    qsort_hole()   usec = 259467 call = 8894 compare = 18141072 copy = 23304
    qsort_random() usec = 757    call = 5    compare = 26667    copy = 7773
Elapsed time is very small.
Comparisons in qsort_random() is less than qsort(3).  

For repeated 100 data 100 times and shuffled :    

    $ for i in `seq 0 99`; do for j in `seq -w 0 99`; do echo $j; done; done |
    > shuf | tee tmp$$ | Debug/Sort -N 10000 -hrV 1
    arguments : -N 10000 -hrV 1
    qsort(3)       usec = 3923 call = 0    compare = 120223 copy = 0
    qsort_hole()   usec = 9265 call = 8754 compare = 510311 copy = 46538
    qsort_random() usec = 2364 call = 256  compare = 104979 copy = 32200
    $ for i in `seq 15`; do Debug/Sort -N 10000 -B -5 -rV 1 tmp$$; sleep 1; done |
    > awk '/random/ {print $7}' | xargs echo
    257 237 250 249 257 241 242 253 247 233 242 245 239 242 238

Calls in 3-way Quicksort would be 99.
However, about 250 calls in qsort_random() is small enough.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  