[Many repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
in input data is an issue of quicksort.
Repeated same data is one of them.
[3-way partitioning](http://algs4.cs.princeton.edu/23quicksort/Quick3way.java.html)
is a solution that divides a partition to 3 partitions;
lesser elements, equal elements, and greater elements than a pivot;
developed by
[J. Bentley](https://en.wikipedia.org/wiki/Jon_Bentley) and 
[D. McIlroy](https://en.wikipedia.org/wiki/Douglas_McIlroy).
However,
it is expensive to move equal elements.
[Dual Pivot Quicksort](http://codeblab.com/wp-content/uploads/2009/09/DualPivotQuicksort.pdf)
developed by Vladimir Yaroslavskiy is a variant of 3 partitioning.  

    $ N=100000; src/random.awk $N | Debug/Sort -N$N -hjV 1
    arguments : -N100000 -hjV 1
    qsort(3)     usec = 55705 call = 0     compare = 1536378 copy = 0
    quick_hole() usec = 48774 call = 69490 compare = 1983100 copy = 807173
    dual_pivot() usec = 60277 call = 6498  compare = 1989494 copy = 2085706
[dual_pivot()](https://github.com/leorge/qmisort/blob/master/dual_pivot.c) :
[dual pivot quicksort](http://grepcode.com/file/repository.grepcode.com/java/root/jdk/openjdk/7-b147/java/util/DualPivotQuicksort.java)
called by **-j** opiton.

dual_pivot() is a hybrid sort of dual pivot quicksort, single pivot quicksort and insertion sort.
The number of calls is very small,
but the number of copies is large.

The following chart exhibits the relative performances of dual_pivot().
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where the elapsed time of quick_hole() at N=2^20=1M is 1.

![dual_pivot](https://github.com/leorge/qmisort/wiki/images/dual_pivot.png)  
> [Data](https://github.com/leorge/qmisort/wiki/text/dual_pivot)  

Dual pivot quicksort is the slowest,
however it is used in
[Java 7](http://sourceforge.net/projects/jdk7src/)
to sort primitives because the copy and comparison are very fast in the case of simple numeric array.

I devised another way to solve the issue.
**Exclusion of continuous equal elements** in partitioning is easy and effective enough,
and the combination with **asymmetric loops** solves other repeated data.  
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
This pseudo code divide a partition to 3 sub-partitions;
less, equal, and greater **or equal** elements.  
In the case of **same** data, outer loop stops at the first element,
then a hole moves to lo.
In inner loop, eq stays at the initial hi,
and hi reaches to lo: the hole doesn't move.
Thus, Partition() returns lo and initial hi,
then the following 2 recursive calls do nothing because N\<2.  
For example:

    $ src/nnnn.awk 9 | xargs echo
    9 9 9 9 9 9 9 9 9
    $ N=10000; src/nnnn.awk $N | Debug/Sort -N $N -hrP $N -V 1
    arguments : -N 10000 -hrP 10000 -V 1
    qsort(3)       usec = 2273   call = 0    compare = 64608    copy = 0
    quick_hole()   usec = 741995 call = 9999 compare = 49995000 copy = 19998
    quick_random() usec = 197    call = 1    compare = 9999     copy = 4
> [nnnn.awk](https://github.com/leorge/qmisort/blob/master/nnnn.awk) :
awk script to generate same data.  
[quick_random()](https://github.com/leorge/qmisort/blob/master/quick_random.c) :
implemented improved pseudo code above called by **-r** option, pivot is a random element.  

The number of calls is 1,
thus a issue of the same data is solved.

Note that the outer loop stops at an equal element, but inner loop doesn't stop.  
If the outer loop watches continuous equal elements like the inner loop,
and input array is **zigzag**(n, 1, n, 1, ..., n, 1) data,
[time complexity](https://en.wikipedia.org/wiki/Time_complexity)
becomes quadratic.
When a pivot is n,
the outer loop reaches to the second last element and sets eq to hi-1,
then partition() returns hi-1 and hi.
Thus, the first recursive call is Quicksort(a, lo, hi-2):
number of element decreases 2.
When a pivot is 1,
the outer loop stops at the first element,
and the inner loop reaches to the second element and sets eq to lo+1,
then partition() returns lo and lo+1.
Thus, the second recursive call is Quicksort(a, lo+2, hi):
number of element decreases 2.  
I found **asymmetric loop** to solve this issue.
When a pivot is 1, behavior is same to above.
However when a pivot is n,
outer loop stops at the first n,
inner loop stops at the last 1,
then all pairs of n and 1 are exchanged
and the partition is divided to (1,1,...,1) and (n,n,...,n).
Divided sub-partitions are sorted soon as above.
Therefore, calls for zigzag data is at least 3.

    $  src/n1n1.awk 12 | xargs echo    # exsample of zigzag data
    12 01 12 01 12 01 12 01 12 01 12 01
    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -hrP $N -D $N -V 1
    arguments : -N 10000 -hrP 10000 -D 10000 -V 1
    qsort(3)       usec = 4643   call = 0    compare = 96164    copy = 0
    quick_hole()   usec = 557411 call = 7500 compare = 37502499 copy = 17500
    quick_random() usec = 836    call = 6    compare = 49975    copy = 5020
> [n1n1.awk](https://github.com/leorge/qmisort/blob/master/n1n1.awk) :
Awk script to generate a zigzag data.  
-D : depth of recursion to generate a random number to choose a pivot.
-D $N is too deep to quit randomization.  

The following command exhibits the number of calls for zigzag data.

    $ # pick up the calls in the 7th field.
    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -rP $N -D $N -V 1 -R 20 |
    > awk '/random/{print $7}' | xargs echo
    3 6 3 4 4 3 6 4 3 3 5 3 5 3 8 3 3 4 5 3
> -R 20 : Repeat the test 20 times  
awk : pattern scanning and processing language in lunux.

The followings are several samples of repeated data.
quick_random() is efficient because the number of calls are very small.  

    $ N=10000; for a in n111 n11n n1nn nn11 nn1n nnn1; do
    > echo "";  echo "$a.awk : `src/$a.awk 12`" | xargs echo
    > src/$a.awk $N | Debug/Sort -N $N -hrP $N -D $N -l 1 -V 1; done

    n111.awk : 12 01 01 01 01 01 01 01 01 01 01 01
    arguments : -N 10000 -hrP 10000 -D 10000 -l 1 -V 1
    qsort(3)       usec = 2194   call = 0    compare = 74594    copy = 0
    quick_hole()   usec = 715742 call = 9999 compare = 49995000 copy = 19999
    quick_random() usec = 179    call = 1    compare = 9999     copy = 4
    
    n11n.awk : 12 01 01 01 01 01 01 01 01 01 01 12
    arguments : -N 10000 -hrP 10000 -D 10000 -l 1 -V 1
    qsort(3)       usec = 2224   call = 0    compare = 74594    copy = 0
    quick_hole()   usec = 754081 call = 9999 compare = 49995000 copy = 19999
    quick_random() usec = 240    call = 7    compare = 13132    copy = 29
    
    n1nn.awk : 12 01 12 12 12 12 12 12 12 12 12 12
    arguments : -N 10000 -hrP 10000 -D 10000 -l 1 -V 1
    qsort(3)       usec = 3103   call = 0    compare = 64608    copy = 0
    quick_hole()   usec = 740593 call = 9999 compare = 49995000 copy = 19999
    quick_random() usec = 441    call = 2    compare = 19996    copy = 9
    
    nn11.awk : 12 12 12 12 12 12 01 01 01 01 01 01
    arguments : -N 10000 -hrP 10000 -D 10000 -l 1 -V 1
    qsort(3)       usec = 1972   call = 0    compare = 64608    copy = 0
    quick_hole()   usec = 772866 call = 9999 compare = 49995000 copy = 24998
    quick_random() usec = 513    call = 3    compare = 19996    copy = 10009
    
    nn1n.awk : 12 12 12 12 12 12 12 12 12 12 01 12
    arguments : -N 10000 -hrP 10000 -D 10000 -l 1 -V 1
    qsort(3)       usec = 3177   call = 0    compare = 64621    copy = 0
    quick_hole()   usec = 739272 call = 9999 compare = 49995000 copy = 19999
    quick_random() usec = 170    call = 2    compare = 10000    copy = 10
    
    nnn1.awk : 12 12 12 12 12 12 12 12 12 12 12 01
    arguments : -N 10000 -hrP 10000 -D 10000 -l 1 -V 1
    qsort(3)       usec = 2502   call = 0    compare = 64621    copy = 0
    quick_hole()   usec = 759903 call = 9999 compare = 49995000 copy = 19999
    quick_random() usec = 262    call = 2    compare = 16702    copy = 10
Shuffled half & half data :  

    $ N=10000; src/nn11.awk $N | shuf | Debug/Sort -N $N -hrP $N -D $N -V 1
    arguments : -N 10000 -hrP 10000 -D 10000 -V 1
    qsort(3)       usec = 2784   call = 0    compare = 94717    copy = 0
    quick_hole()   usec = 545316 call = 8731 compare = 37356620 copy = 19971
    quick_random() usec = 1019   call = 5    compare = 39989    copy = 5035
> shuf : linux command to generate random permutations  

Shuffled 3 data :  

    $ N=10000; for i in `seq 1 $N`; do echo 11111; echo 55555; echo 99999
    > done | shuf | Debug/Sort -N $N -hrP $N -D $N -V 1
    arguments : -N 10000 -hrP 10000 -D 10000 -V 1
    qsort(3)       usec = 4637   call = 0    compare = 94766    copy = 0
    quick_hole()   usec = 569027 call = 8742 compare = 37255208 copy = 19946
    quick_random() usec = 422    call = 3    compare = 19996    copy = 4935
> seq : linux command to print a sequence of numbers.

100 data 100 times and shuffled :    

    $ N=10000; for i in `seq 0 99`; do for j in `seq -w 0 99`; do echo $j; done
    > done | shuf | tee data | Debug/Sort -N $N -hrP $N -D $N -V 1
    arguments : -N 10000 -hrP 10000 -D 10000 -V 1
    qsort(3)       usec = 4586 call = 0    compare = 120252 copy = 0
    quick_hole()   usec = 9004 call = 8777 compare = 498744 copy = 46949
    quick_random() usec = 2496 call = 248  compare = 101089 copy = 32663
    $ Debug/Sort -N $N -rP $N -D $N -V 1 -R 15 data |
    > awk '/random/ {print $7}' | xargs echo  # pickup calls
    253 252 251 250 239 260 248 230 245 246 224 258 234 233 250
> tee : linux command to read from standard input and write to standard output and files

The number of calls in 3-way quicksort would be 99.
However, about 250 calls in quick_random() is small enough.  

The issue of repeated data is solved.  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Secure quicksort](https://github.com/leorge/qmisort/wiki/Secure-Quicksort)  
[Next] : [Malicious data](https://github.com/leorge/qmisort/wiki/Malicious-data)  

