[**Rewriting now**]  
[Merge sort](https://en.wikipedia.org/wiki/Merge_sort)
divides an array to two half sub-array recursively until a sub-array contains 1 element.
then merges back divided two sub-array choosing smaller element of them repeatedly.
As a result, a merged array is sorted.
In merging,
when a sub-array empties,
another sub-array is appended to the merged array without comparison.
Therefore, if a single element is remained in every merging,
the number of comparisons becomes maximum.

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=`echo 2^10 | bc`; src/merge.pl $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 470   call = 0    compare = 9217 copy = 0
    merge_sort() usec = 272   call = 1023 compare = 9217 copy = 10240
[merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
Perl script to generate data for the worst case.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
Array sort of merge sort.  

The depth of recursion is 10 and N=2^10=1024,
thus the number of copies A is 1024*10=10240.
The number of remained single element is equal to the number of calls B is 1023.
They are appended to a merged array without comparison,
therefore the number of comparisons is A-B = 10240-1023 = 9217.
The number of calls is N-1 because a recursive call is
equal to inserting a gap between 2 elements.

The number of comparisons for random data is less than the worst case.

    $ N=1024; for s in merge.pl random.awk; do src/$s $N |
    > Debug/Sort -N $N -m -V 1 | tail - 1; done
    merge_sort() usec = 274 call = 1023 compare = 9217 copy = 10240
    merge_sort() usec = 338 call = 1023 compare = 8912 copy = 9935
    $ # The number of comparisons is at the 10th field.
    $ for i in `seq 1 10`; do src/random.awk $N |
    > Debug/Sort -N $N -mV 1 | tail -1; sleep 1; done |
    > awk '{print $10}' | xargs echo
    8945 8939 8922 8958 8961 8945 8975 8967 8946 8928
    $ src/esd.awk 8945 8939 8922 8958 8961 8945 8975 8967 8946 8928
    mean = 8949 esd = 17   0 %
The numbers of copies and calls are decreased from the worst case,
but not so different.
In the number of comparisons,
the worst case is only 3% increased from random case: 9217/8949=1.03.
Thus, we need not worry about the worst case.
This is a **merit** of merge sort.  

Time complexity of quicksort is *O*(*n*^2).
This is a **advantage** of merge sort to quicksort.

For random data,
comparisons of merge_sort() is less than quicksort.
This is another **advantage**.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -mfdwhr3 -D 3 -L 1 -V 1
    arguments : -N 100000 -mfdwhr3 -D 3 -L 1 -V 1
    qsort(3)        usec = 57291 call = 0     compare = 1536044 copy = 0
    merge_sort()    usec = 55582 call = 99999 compare = 1536044 copy = 1636043
    qsort_first()   usec = 58569 call = 64423 compare = 2152886 copy = 1163913
    qsort_middle()  usec = 62619 call = 63542 compare = 2233297 copy = 1334391
    qsort_med3()    usec = 57754 call = 63577 compare = 1836508 copy = 1375719
    quick_hole()    usec = 50263 call = 69552 compare = 2033086 copy = 807634
    quick_random()  usec = 51538 call = 62729 compare = 2020805 copy = 875408
    quick_random3() usec = 53774 call = 62718 compare = 1735337 copy = 901048
The number of comparisons in merge sort is the least.  

However, merge sort has 2 **disadvantages** to quicksort.  
Space complexity of quicksort is *O*(log(*n*)),
and that of merge sort is *O*(*n*).  
[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
is an optimized merge sort written by
[Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne),
that copies an source array and use them alternately.

    A : (3, 1, 2, 0)        Source array A

    A : (3, 1, 2, 0)        Copy and divide A to B
    B : (3, 1), (2, 0)

    A : (3), (1), (2), (0)
    B : (3, 1), (2, 0)      Divide B to A

    A : (3), (1), (2), (0)  Merge A to B
    B : (1, 3), (0, 2)      

    A : (0, 1, 2, 3)        
    B : (1, 3), (0, 2)      Merge B to A

    A : (0, 1, 2, 3)        Discard B
The copy of source array requires a large memory if N is large.  

The number of copies in merge_sort() is much more than quicksort.
In Quicksort, probability of copies after comparisons is about 0.5.
In merge_sort(), copies are comparisons + calls; 1536218 + 99999 = 1636217.
This is another **disadvantage**.
<!-- Therefore, quicksort is faster than merge sort.(described later) -->

If a pivot is chosen from several elements in quicksort,
efficiency is decreased when N is small.
This is another **disadvantage** of quicksort.  
The following table is the rate of division in partitioning by median-of-3.  
Rate is `left/(left+right)` in number of elements.
Range of 0.5 is [0.45, 0.55).
Left index is log2(N).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -3V 2 |
    > src/rate.awk | expand -t 4
    qsort_med3()
        0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  640                                     1034
    01  334         222     465     229         411
    02  151 25  103 181 118 164 106 66  237 20  180
    03      39  49  103 104 139 100 94  86  37  4
    04      14  50  46  62  82  77  51  43  13  6
    05  1   12  23  29  33  38  36  28  29  6   
    06      9   7   13  25  19  15  18  13  2   3
    07      4   7   8   14  12  7   8   7   5   
    08      1   4   4   3   5   5   4   3   3   
    09          1   1   6   2       2   1   1   
    10                  3   2       2   1       
    11                  2       1               
    12      1       1       1                   
    13                          1       

I think that hybrid sort with merge sort is better than entire quicksort,
because
merge sort is not so degraded by worst input data,
comparisons of merge sort is less than quicksort in random data,
demerit of merge sort is not a critical defect if N is small.
Demerit of quicksort is not appeared while N is large.
Quicksort and merge sort is complementary to each other.
**QM sort** is an abbr. of **Q**uicksort and **M**erge sort.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -mhqC 3 -L 1000 -A m -V 1
    arguments : -N 100000 -mhqC 3 -L 1000 -A m -V 1
    arguments : -N 100000 -mhqC 3 -L 1000 -A m -V 1
    qsort(3)       usec = 55592 call = 0      compare = 1536741 copy = 0
    merge_sort()   usec = 62771 call = 99999  compare = 1536741 copy = 1636740
    qsort_hole()   usec = 54197 call = 69484  compare = 2075331 copy = 796605
    qsort_hybrid() usec = 59964 call = 100000 compare = 1698794 copy = 1250179
-L 1000 : quicksort while N>1000.  
-A m : change algorithm to merge sort.  

Copies of merge_sort() and qsort_hybrid() are larger than qsort_hole(),
and they are slow at a glance.
Therefore,
[indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
of merge sort is better.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -mhqC 3 -I m -L 1000 -A M -V 1
    arguments : -N 100000 -mhqC 3 -I m -L 1000 -A M -V 1
    arguments : -N 100000 -mhqC 3 -I m -L 1000 -A M -V 1
    qsort(3)         usec = 50548 call = 0      compare = 1536422 copy = 0
    merge_sort()     usec = 58899 call = 99999  compare = 1536422 copy = 1636421
    qsort_hole()     usec = 49492 call = 69408  compare = 2048546 copy = 801298
    qsort_hybrid()   usec = 53215 call = 100000 compare = 1640386 copy = 451263
    merge_pointer(*) usec = 49216 call = 99999  compare = 1536422 copy = 100011
[merge_index()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
Indirect merge sort.  
-A M : change algorithm to indirect merge sort.  

Copies of merge_index() is decreased nearly to N.
Comparisons and copies of array_sort() are intermediate between Quicksort and merge_index().  

The following chart exhibits performance in various N.
X axis is log2(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort_hole() at N=2^20=1M is 1.  
![QMsort](https://github.com/leorge/qmisort/wiki/images/QMsort.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/QMsort).  
QM sort (qsort_hybrid) is the fastest.

qsort_hybrid() is tolerant of 
[intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input) data.  
sorted data :

    $ N=10000; src/sorted.awk $N | Debug/Sort -N $N -fhqC 3 -L 1000 -A M -V 1
    arguments : -N 10000 -fhqC 3 -L 1000 -A M -V 1
    arguments : -N 10000 -fhqC 3 -L 1000 -A M -V 1
    qsort(3)       usec = 2081   call = 0     compare = 64608    copy = 0
    qsort_first()  usec = 734084 call = 9999  compare = 50014998 copy = 0
    qsort_hole()   usec = 654837 call = 9999  compare = 49995000 copy = 19998
    qsort_hybrid() usec = 1747   call = 10000 compare = 85812    copy = 60

same data :

    $ for i in `seq 1 $N`; do echo 9999; done |
    > Debug/Sort -N $N -hqC 3 -L 1000 -A M -V 1
    arguments : -N 10000 -hqC 3 -L 1000 -A M -V 1
    qsort(3)       usec = 1644   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 684384 call = 9999 compare = 49995000 copy = 19998
    qsort_hybrid() usec = 167    call = 1    compare = 10002    copy = 4
median-of-3 killer :

    $  N=10000; src/median3.awk $N | Debug/Sort -N $N -3hqC 3 -L 1000 -A M -V 1
    arguments : -N 10000 -3hqC 3 -L 1000 -A M -V 1
    qsort(3)       usec = 2454   call = 0     compare = 64621    copy = 0
    qsort_med3()   usec = 361727 call = 5001  compare = 25024987 copy = 30009
    qsort_hole()   usec = 678003 call = 9999  compare = 49995000 copy = 29997
    qsort_hybrid() usec = 1468   call = 10000 compare = 84209    copy = 10053
valley pattern : wrong input data for most algorithms

    $ N=10000; src/valley.awk $N | Debug/Sort -N $N -fd3hqC 3 -L 1000 -A M -V 1
    arguments : -N 10000 -fd3hqC 3 -L 1000 -A M -V 1
    qsort(3)       usec = 2351  call = 0     compare = 71807   copy = 0
    qsort_first()  usec = 7900  call = 6720  compare = 380894  copy = 93984
    qsort_middle() usec = 31675 call = 5696  compare = 1973602 copy = 79428
    qsort_med3()   usec = 7622  call = 6511  compare = 343974  copy = 107412
    qsort_hole()   usec = 6487  call = 6649  compare = 403154  copy = 67196
    qsort_hybrid() usec = 2484  call = 10000 compare = 97177   copy = 30636
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)