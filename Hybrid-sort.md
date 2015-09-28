[**Rewriting now**]  
[Merge sort](https://en.wikipedia.org/wiki/Merge_sort)
divides an array to two half sub-array recursively until a sub-array contains 1 element.
then merges back divided two sub-array choosing smaller element of them repeatedly.
As a result, a merged array is sorted.

Simple merge sort duplicates source array and use them alternately as below.

    A : (c, d, b, a)      source array A

    A : (c, d, b, a)      duplicate and divide A to B
    B : (c, d), (b, a)

    A : (c), (d), (b, a)
    B : (c, d), (b, a)    divide (c, d) in B to A

    A : (c), (d), (b, a)  move (c) in A to B
    B : (c, d), (b, a)    append (d) in A to B

    A : (-, -), (b), (a)
    B : (c, d), (b, a)    Divide (b, a) in B to A

    A : (-, -), (b), (a)  move (b) in B to A
    B : (c, d), (a, b)    Append (a) in B to A.

    A : (-, -, -, -)      Move (a) in B to A.
    B : (c, d), (a, b)    Append (b), (c, d) in B to A

    A : (a, b, c, d)      Discard B
Note that no elements moves while dividing.  
In merging,
when a sub-array empties,
another sub-array is appended to the merged array without comparison.
Thus, if a single element is remained in every merging,
the number of comparisons becomes maximum.

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=`echo 2^10 | bc`; src/merge.pl $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 470   call = 0    compare = 9217 copy = 0
    merge_sort() usec = 272   call = 1023 compare = 9217 copy = 10240
> [merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
perl script to generate data to maximize the number of comparisons.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort called by -m option.  

The depth of recursion is 10 and N=2^10=1024,
thus the number of copies is 1024*10=10240 --(A).
The number of remained single element is equal to the number of calls 1023 --(B).
They append to a merged array without comparison,
therefore the number of comparisons is A-B = 10240-1023 = 9217.
The number of calls is N-1 because a partitioning is
equal to inserting a gap between 2 elements.

The number of comparisons for random data is less than above.

    $ N=1024; for i in `seq 1 10`; do src/random.awk $N |
    > Debug/Sort -N $N -mV 1 | tail -1 | tee /dev/stderr
    > sleep 1; done | awk '{print $10}' | xargs src/esd.awk
    merge_sort() usec = 482 call = 1023 compare = 8976 copy = 9999
    merge_sort() usec = 300 call = 1023 compare = 8954 copy = 9977
    merge_sort() usec = 329 call = 1023 compare = 8948 copy = 9971
    merge_sort() usec = 288 call = 1023 compare = 8942 copy = 9965
    merge_sort() usec = 313 call = 1023 compare = 8937 copy = 9960
    merge_sort() usec = 315 call = 1023 compare = 8954 copy = 9977
    merge_sort() usec = 346 call = 1023 compare = 8950 copy = 9973
    merge_sort() usec = 376 call = 1023 compare = 8936 copy = 9959
    merge_sort() usec = 309 call = 1023 compare = 8971 copy = 9994
    merge_sort() usec = 345 call = 1023 compare = 8958 copy = 9981
    mean = 8953	esd = 13	  0 %
The numbers of copies and calls are decreased from the worst case,
but not so different.
In the number of comparisons,
the worst case is only 3% increased from random case: 9217/8953=1.03.
Thus merge sort appears inefficient.  
However, the number of comparisons in merge sort is less than quicksort for random data,

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -mfd3hrC 3 -D 3 -L 1 -V 1
    arguments : -N 100000 -mfd3hrC 3 -D 3 -L 1 -V 1
    qsort(3)       usec = 49476 call = 0     compare = 1536446 copy = 0
    merge_sort()   usec = 60852 call = 99999 compare = 1536446 copy = 1636445
    qsort_first()  usec = 63405 call = 64449 compare = 2097821 copy = 1163457
    qsort_middle() usec = 66384 call = 63733 compare = 2023983 copy = 1361004
    qsort_med3()   usec = 56678 call = 63508 compare = 1883838 copy = 1365357
    quick_hole()   usec = 48343 call = 69499 compare = 2033262 copy = 804642
    quick_random() usec = 52419 call = 62401 compare = 1777103 copy = 896035
The number of comparisons in merge sort is the least.  

Merge sort has 2 **disadvantages** to quicksort.  
Space complexity of quicksort is *O*(log(*n*)).
On the other hand,
space complexity of merge sort is *O*(*n*) because the input array is duplicated.

The number of copies in merge sort is much more than in quicksort.
In Quicksort, probability of copies after comparisons is about 0.5.
In merge sort, copies are comparisons + calls.
This is another **disadvantage** of merge sort.
Therefore, I think that
[**indirect sort**](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is suitable for merge sort in C language.
Because indirect sort reduce the number of copies,

In quicksort, efficiency is decreased when N is small.
This is an **demerit** of quicksort.
The following table is the rate of division sampled
[again](https://github.com/leorge/qmisort/wiki/Choice-of-pivot).

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1372                                              346
    01   608            157       307       153            256
    02   335  23   113  133  87   154  80   64   185  30   110
    03   22   66   67   99   103  122  99   83   72   32   
    04   8    26   53   64   67   60   49   42   51   20   
    05   3    7    18   36   36   45   36   37   24   15   
    06   1    9    7    9    15   22   18   16   9    5    
    07        2    6    11   11   6    7    15   8    3    1
    08        1    9    4    3    6    2    4    4    2    
    09        3         2    5    3    2         1    2    
    10                  1    2    2         1         3    
    11                  1    2         1         1         
    12                            1                        
    13                  1                                
I think that hybrid sort with merge sort is better than entire quicksort,
because
merge sort is not so degraded by worst input data,
comparisons of merge sort is less than quicksort in random data,
demerit of merge sort is not a critical defect if N is small.
Demerit of quicksort is not appeared while N is large.
Quicksort and merge sort is complementary to each other.

    $ N=100000; src/random.awk $N |
    > Debug/Sort -N $N -mh3r -C 3 -D 0 -qA M -I m -V 1
    arguments : -N 100000 -mh3r -C 3 -D 0 -qA M -I m -V 1
    qsort(3)         usec = 53854 call = 0      compare = 1536355 copy = 0
    merge_sort()     usec = 57303 call = 99999  compare = 1536355 copy = 1636354
    qsort_med3()     usec = 59194 call = 63491  compare = 1881338 copy = 1367976
    quick_hole()     usec = 53558 call = 69528  compare = 1979724 copy = 808281
    quick_random()   usec = 53371 call = 62311  compare = 1770305 copy = 897706
    quick_hybrid()   usec = 62188 call = 100000 compare = 1602897 copy = 301083
    merge_pointer(*) usec = 54865 call = 99999  compare = 1536355 copy = 100007
> [quick_hybrid](https://github.com/leorge/qmisort/blob/master/quick_hybrid.c) :
hybrid quicksort called by **-q** option.  
-A M : change algorithm to entire indirect merge sort.  
merge_pointer : Indirect merge sort called by **-I m** option.  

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