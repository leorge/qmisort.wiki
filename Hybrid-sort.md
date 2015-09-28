[Merge sort](https://en.wikipedia.org/wiki/Merge_sort)
divides an array to two half sub-array recursively until a sub-array contains 1 element.
then merges back divided two sub-array choosing smaller element of them repeatedly.
As a result, a merged array is sorted.
In merging,
when a sub-array empties,
another sub-array is appended to the merged array without comparison.

[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
is an optimized merge sort written by
[Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne),
that copies an source array and use them alternately.

    A : (e, a, b, d, c)        source array A

    A : (e, a, b, d, c)        copy and divide A to B
    B : (e, a), (b, d, c)

    A : (e), (a), (b, d, c)
    B : (e, a), (b, d, c)      divide (e, a) in B to A

    A : (e), (a), (b, d, c)    move (a) in A to B
    B : (a, e), (b, d, c)      append (e) in A to B

    A : (a, e), (b), (d, c)
    B : (a, e), (b, d, c)      Divide (b, d, c) in B to A

    A : (a, e), (b), (d, c)    Divide (d, c) in A to B
    B : (a, e), (b), (d), (c)

    A : (a, e), (b), (c, d)    move (c) in B to A
    B : (e, a), (b), (d), (c)  Append (d) in B to A.

    A : (a, e), (b), (c, d)    Move (b) in A to B
    B : (a, e), (b, c, d)      Append (c, d) in A to B

    A : (a, b, c, d, e)        Move (a) in B to A.
    B : (a, e), (b, c, d)      Append (b), (c), (d), (e) in B to A

    A : (a, b, c, d, e)        Discard B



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
Array sort of merge sort called by -m option.  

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
The worst time complexity of quicksort is *O*(*n*^2).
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

The number of copies in merge_sort() is much more than in quicksort.
In Quicksort, probability of copies after comparisons is about 0.5.
In merge_sort(), copies are comparisons + calls.
This is another **disadvantage** of merge sort.
Therefore, I think that
[**indirect sort**](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is suitable for merge sort.

In quicksort, efficiency is decreased when N is small.
This is another **demerit** of quicksort.
The following table is the rate of division in partitioning by median-of-3.
Rate is `left/(left+right)` in number of elements.
Range of 0.5 is [0.45, 0.55).
Left index is log2(N).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -3V 2 |
    > src/rate.awk | expand -t 4
    quick_random3()
        0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  1349                                        340
    01  539         165     303     146         265
    02  325 27  82  167 91  144 84  74  169 31  128
    03  104 68  77  100 95  82  79  68  75  78  45
    04  8   29  47  55  71  62  75  40  43  16  1
    05  4   13  22  39  31  40  31  35  21  13  
    06  1   9   12  19  16  20  21  17  12  4   1
    07      4   6   9   4   10  7   10  5   5   
    08      2   4   7   2   6   4   4   3       
    09          3   3   4       3   2   1   1   
    10      1       1   2   1   2       2       
    11                  1       1               
    12                  2                       
    13      1   1                               
I think that hybrid sort with merge sort is better than entire quicksort,
because
merge sort is not so degraded by worst input data,
comparisons of merge sort is less than quicksort in random data,
demerit of merge sort is not a critical defect if N is small.
Demerit of quicksort is not appeared while N is large.
Quicksort and merge sort is complementary to each other.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N  -mI m -h3qA M -V 1
    arguments : -N 100000 -mI m -h3qA M -V 1
    qsort(3)         usec = 57585 call = 0      compare = 1535896 copy = 0
    merge_sort()     usec = 62588 call = 99999  compare = 1535896 copy = 1635895
    quick_hole()     usec = 48520 call = 69553  compare = 2060754 copy = 804917
    quick_random3()  usec = 62674 call = 57183  compare = 1846463 copy = 890039
    quick_hybrid()   usec = 50199 call = 100000 compare = 1582797 copy = 299629
    merge_pointer(*) usec = 50741 call = 99999  compare = 1535896 copy = 100009
[quick_hybrid](https://github.com/leorge/qmisort/blob/master/quick_hybrid.c) :
hybrid quicksort called by -q option.  
-A M : change algorithm to entire indirect merge sort.  
merge_pointer : Indirect merge sort called by -I m option.  

The following chart exhibits performance in various N.
X axis is log2(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort_hole() at N=2^20=1M is 1.  
![QMsort](https://github.com/leorge/qmisort/wiki/images/hybrid_sort16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/hybrid_sort).  
quick_hybrid is the fastest.

quick_hybrid is secure as quick_random3.

    $ N=100000; for s in random.awk nnnn.awk n111.awk n11n.awk n1n1.awk \
    > n1nn.awk nn11.awk nn1n.awk nnn1.awk sorted.awk reverse.awk median3.awk \
    > swap3.pl middle.pl hole_middle.pl valley.awk merge.pl; do src/$s $N | 
    > Debug/Sort -N $N -qA M -V 1 | tail -1 | 
    > awk -v s=$s 'BEGIN{OFS="\t"}{$1=s;print}' ; done
    random.awk     usec = 56520 call = 100000 compare = 1602822 copy = 300400
    nnnn.awk       usec = 1534  call = 1      compare = 100002  copy = 4
    n111.awk       usec = 1268  call = 1      compare = 100002  copy = 4
    n11n.awk       usec = 9200  call = 7709   compare = 613560  copy = 7751
    n1n1.awk       usec = 4542  call = 4      compare = 300003  copy = 50014
    n1nn.awk       usec = 2672  call = 2      compare = 200002  copy = 9
    nn11.awk       usec = 3582  call = 3      compare = 200005  copy = 100009
    nn1n.awk       usec = 1344  call = 3      compare = 100003  copy = 6
    nnn1.awk       usec = 2361  call = 2      compare = 178142  copy = 10
    sorted.awk     usec = 22246 call = 100000 compare = 1024143 copy = 64
    reverse.awk    usec = 25487 call = 100000 compare = 1033754 copy = 150060
    median3.awk    usec = 25428 call = 100000 compare = 1018583 copy = 100061
    swap3.pl       usec = 25389 call = 100000 compare = 1246666 copy = 254133
    middle.pl      usec = 33727 call = 100000 compare = 1229774 copy = 247593
    hole_middle.pl usec = 33771 call = 100000 compare = 1322853 copy = 247468
    valley.awk     usec = 32534 call = 100000 compare = 1155648 copy = 306128
    merge.pl       usec = 56165 call = 100000 compare = 1560561 copy = 313006
The number or comparisons for random data is maximum,
thus there is no problem.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  
[Next] : [Large Boundary](https://github.com/leorge/qmisort/wiki/Large-Boundary)  