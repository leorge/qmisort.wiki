[Many repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
in input data is an issue of quick sort.
Repeated **same** data is one of them.
[3-way partitioning](http://algs4.cs.princeton.edu/23quicksort/Quick3way.java.html)
is a solution that divides a partition to 3 partitions;
less than, equal to, and greater than the pivot
developed by J. Bentley and D. McIlroy.
However,
**exclude continuous equal elements** from partitioning
is enough to prevent from quadratic.  
The following code is improved pseudo code.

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
        eq = -1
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
This pseudo code divide an array to 3 partitions;
less, equal, and greater **or equal** elements.  
For the same data, outer loop stops at the first element,
then a hole becomes lo.
In inner loop, eq stays at the initial hi,
and hi reaches to the hole.
Thus, Partition() returns lo and initial hi,
then the following recursive Quicksort() do nothing.

    $ src/nnnn.awk 9 | xargs echo
    9 9 9 9 9 9 9 9 9
    $ N=10000; src/nnnn.awk $N | Debug/Sort -N $N -haV r -L 1 -r 3 -D 1
    arguments : -N 10000 -haV r -L 1 -r 3 -D 1
    qsort(3)       usec = 1936   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 691308 call = 9999 compare = 49995000 copy = 19998
    hybrid_array() usec = 180    call = 1    compare = 9999     copy = 4
[nnnn.awk](https://github.com/leorge/qmisort/blob/master/nnnn.awk) :
awk script to output the same data.  
[hybrid_array](https://github.com/leorge/qmisort/blob/master/hybrid_array.c) :
hybrid sorting of quick sort and another algorithm with hole scheme.  
-V r : pivot is a random element for hybrid_array().  
-L 1 : changes algorithm if N<=1 for hybrid_array(); i.e. not hybrid.  
-r 3 : generates a random number until depth of recursive call reaches to 3.  

Comparisons in hybrid_array() decreased to N-1,
Calls is **1** because calls is not counted up if N=1.  

Note that outer loop stops at equal element.
If the outer loop watches continuous eq elements like inner loop,
and input data is
[**zigzag**](https://github.com/leorge/qmisort/blob/master/n1n1.awk)(n, 1, n, 1, ..., n, 1),
time complexity becomes quadratic.
When a pivot is n, outer loop reaches to the last element and sets eq to hi-1,
then partition() returns hi-1 and hi.
Thus, the first recursive call is Quicksort(a, lo, hi-2);
number of element decreases 2.
When a pivot is 1, outer loop stops at the first element n,
and inner loop reaches to the first element and sets eq to lo+1,
then partition() returns lo and lo+1.
Thus, the second recursive call is Quicksort(a, lo+2, hi);
number of element decreases 2.
This is inefficient.  
**Asymmetric loop** solve this.
When pivot is 1, behavior is same to above.
However when pivot is n,
all of 1 and n are exchanged
and the partition is divided to (1,1,...,1) and (n,n,...,n).
Divided sub-partitions are sorted by once call as above.
Therefore, calls for zigzag data is at least 3.

    $  src/n1n1.awk 9 | xargs echo    # sample of zigzag data
    9 1 9 1 9 1 9 1
    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 3292   call = 0    compare = 96164    copy = 0
    qsort_hole()   usec = 525095 call = 7500 compare = 37502499 copy = 17500
    hybrid_array() usec = 387    call = 3    compare = 19996    copy = 5012
    $ # pick up the calls in the 7th field.
    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -aV r -L 1 -r $N -R 20 -D 1 |
    > awk '/hybrid/{print $7}' | xargs echo
    3 6 3 4 4 3 6 4 3 3 5 3 5 3 8 3 3 4 5 3
-r $N : generates a random number in every recursive call because $N is unreachable depth.  
-R 20 : Repeat the test 20 times

The followings are several samples of repeated data.
All of hybrid_array() is efficient.  

[First is large](https://github.com/leorge/qmisort/blob/master/n111.awk)
(n, 1, 1, ...., 1)

    $ src/n111.awk 9 | xargs echo
    9 1 1 1 1 1 1 1 1
    $ N=10000; src/n111.awk $N | Debug/Sort -N $N -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 2085   call = 0    compare = 74594    copy = 0
    qsort_hole()   usec = 737178 call = 9999 compare = 49995000 copy = 19999
    hybrid_array() usec = 186    call = 1    compare = 9999     copy = 4
[Last is small](https://github.com/leorge/qmisort/blob/master/nnn1.awk)
(n,..., n, n, 1)

    $ src/nnn1.awk 9 | xargs echo
    9 9 9 9 9 9 9 9 1
    $ N=10000; src/nnn1.awk $N | Debug/Sort -N $N -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 1486   call = 0    compare = 64621    copy = 0
    qsort_hole()   usec = 663921 call = 9999 compare = 49995000 copy = 19999
    hybrid_array() usec = 352    call = 2    compare = 18405    copy = 10
[Half & half](https://github.com/leorge/qmisort/blob/master/nn11.awk)
(n,.., n, 1,.., 1) :  

    $ src/nn11.awk 9 | xargs echo
    9 9 9 9 9 1 1 1 1
    $ N=10000; src/nn11.awk $N | Debug/Sort -N $N -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 1956   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 738011 call = 9999 compare = 49995000 copy = 24998
    hybrid_array() usec = 621    call = 5    compare = 39989    copy = 10015

Shuffled half & half data :  

    $ src/nn11.awk 9 | shuf | xargs echo
    1 1 9 1 1 9 9 9 9
    $ N=10000; src/nn11.awk $N | shuf | Debug/Sort -N $N -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 4712   call = 0    compare = 94489    copy = 0
    qsort_hole()   usec = 554986 call = 8763 compare = 37371768 copy = 20016
    hybrid_array() usec = 503    call = 3    compare = 19995    copy = 4990
shuf : linux command to generate random permutations  

Shuffled 3 data :  

    $ N=10000; for i in `seq 1 $N`; do echo 11111; echo 55555; echo 99999;
    > done | shuf | Debug/Sort -N $N -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 2765   call = 0    compare = 103957   copy = 0
    qsort_hole()   usec = 268087 call = 8893 compare = 18142466 copy = 23336
    hybrid_array() usec = 1256   call = 8    compare = 49891    copy = 7825
seq : linux command to print a sequence of numbers.

Repeated 100 data 100 times and shuffled :    

    $ for i in `seq 0 99`; do for j in `seq -w 0 99`; do echo $j; done;
    > done | shuf | tee data | Debug/Sort -N 10000 -haV r -L 1 -r $N -D 1
    arguments : -N 10000 -haV r -L 1 -r 10000 -D 1
    qsort(3)       usec = 2759 call = 0    compare = 120288 copy = 0
    qsort_hole()   usec = 7627 call = 8799 compare = 484313 copy = 47114
    hybrid_array() usec = 2301 call = 241  compare = 101453 copy = 32284
    $ # Repeat test and extract calls
    $ for i in `seq 15`; do Debug/Sort -N 10000 -haV r -L 1 -r $N -D 1 data;
    > sleep 1; done | awk '/hybrid/ {print $7}' | xargs echo
    253 252 251 250 239 260 248 230 245 246 224 258 234 233 250

Calls in 3-way Quicksort would be 99.
However, about 250 calls in hybrid_array() is small enough.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)
