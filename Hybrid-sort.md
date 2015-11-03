[**Rewriting now**]  
If N is small and a pivot is median of several elements, quicksort decrease efficiency.  
The following table exhibits the efficiency by the rate of division.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC l -l 8 -D 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1353                                              361
    01   527            155       305       158            284
    02   309  23   95   164  95   126  91   57   224  29   119
    03   27   58   63   119  110  112  102  61   64   25   
    04   11   20   47   79   57   61   77   49   52   22   2
    05   1    6    14   29   32   53   47   31   17   5    1
    06        1    8    12   23   31   23   18   7    1    
    07             5    8    11   15   10   5    6    1    
    08             2    2    6    6    8    3    1         
    09                  1    5    1    5    3              
    10                  2         2    1    2    1         
    11                       1    1         1              
    12                  1         1                        
    13                                 1                   
> -l 8 option is different from the table in a
[former page](https://github.com/leorge/qmisort/wiki/Choice-of-pivot).

I suggest to switch algorithm to indirect
[merge sort](https://en.wikipedia.org/wiki/Merge_sort)
when N becomes small.
Because the number of comparisons in merge sort is 10% less than in quicksort,
and dependency of merge sort to data sequence is small,
however a simple merge sort requires large work space if N is large,
and the number of copies in merge sort is about 2 times in quicksort.
Disadvantages of merge sort are reduced in indirect sort and in small N.

Differences between merge sort and quicksort in number are below.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -mrC l -l 8 -D 3 -V 1
    arguments : -N 10000 -mrC l -l 8 -D 3 -V 1
    qsort(3)       usec = 5511 call = 0    compare = 120406 copy = 0
    merge_sort()   usec = 4389 call = 9999 compare = 120406 copy = 130405
    quick_random() usec = 3595 call = 6205 compare = 132946 copy = 74885

Merge sort divides an array to 2 half sub-array recursively until a sub-array contains 1 element,
then merges back divided two sub-arrays choosing lesser element of them iteratively.
As a result, the merged array is sorted.

Simple merge sort duplicates source array and use them alternately as below.

    A : (c, d, b, a)      Source array A.

    A : (c, d, b, a)      Duplicate and divide A to B.
    B : (c, d), (b, a)

    A : (c), (d), (b, a)
    B : (c, d), (b, a)    Divide (c, d) in B to A.

    A : (c), (d), (b, a)  Move (c) in A to B,
    B : (c, d), (b, a)    append (d) in A to B.

    A : (-, -), (b), (a)
    B : (c, d), (b, a)    Divide (b, a) in B to A.

    A : (-, -), (b), (a)  Move (b) in B to A,
    B : (c, d), (a, b)    append (a) in B to A.

    A : (-, -, -, -)      Move (a) in B to A,
    B : (c, d), (a, b)    append (b), (c, d) in B to A.

    A : (a, b, c, d)      Discard B.
When a sub-array empties,
another sub-array is appended to the merged array without comparison.
Thus, the number of copies is added number of comparisons and calls.

In merge sort, 9999 + 120406 = 130405.
The number of copies 

However the number of copies of merge sort is about 2 times of quicksort.
Because probability of copies after comparisons is about 0.5 in quicksort.
In merge sort, copies are comparisons + calls.  


if a single element is remained in every merge,
the number of comparisons is maximum.

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=`echo 2^10 | bc`; src/merge.pl $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 470   call = 0    compare = 9217 copy = 0
    merge_sort() usec = 272   call = 1023 compare = 9217 copy = 10240
> [merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
perl script to generate data to maximize the number of comparisons.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort called by **-m** option.  

In this case, all of the numbers of times are calculable.
The number of copies is 1024*10=10240 --(A) as above,
because all of elements are copied to another array in every recursive calls,
and the depth of recursion is 10 and N=1024.
The number of calls is N-1 = 1023 --(B) as above,
because every recursive call divides an array,
it equals to insert a gap between 2 elements.
The number of comparisons is (A)-(B) = 10240-1023 = 9217 as above,
because a remained single element moves without comparison,
it equals to the number of merges in every recursive calls,
thus it equals to the number of recursive calls.

The number of comparisons for random data is less than above.

    $ N=1024; for i in `seq 1 10`; do src/random.awk $N |
    > Debug/Sort -N $N -mV 1 | tail -1 | tee /dev/stderr
    > done | awk '{print $10}' | xargs src/esd.awk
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
however they are not so different.
The number of comparisons in the worst case increases only 3% from a random case: 9217/8953=1.03.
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
This is an advantage of merge sort to quicksort.

However, merge sort has 2 **disadvantages** to quicksort.  
Space complexity of quicksort is *O*(log(*n*)),
on the other hand,
space complexity of merge sort is *O*(*n*) because the input array is duplicated.
Another disadvantage is the number of copies.
In quicksort, probability of copies after comparisons is about 0.5.
In merge sort, copies are comparisons + calls.  
Therefore,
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
    > Debug/Sort -N $N -m3hr -C 3 -D 3 -qA M -I m -V 1
    arguments : -N 100000 -m3hr -C 3 -D 3 -qA M -I m -V 1
    qsort(3)         usec = 51685 call = 0      compare = 1536529 copy = 0
    merge_sort()     usec = 57566 call = 99999  compare = 1536529 copy = 1636528
    qsort_med3()     usec = 58444 call = 63654  compare = 1849300 copy = 1371351
    quick_hole()     usec = 55757 call = 69461  compare = 2124268 copy = 794893
    quick_random()   usec = 53334 call = 62408  compare = 1773136 copy = 897497
    quick_hybrid()   usec = 51535 call = 100000 compare = 1573670 copy = 297703
    merge_pointer(*) usec = 54190 call = 99999  compare = 1536529 copy = 100008
> [quick_hybrid](https://github.com/leorge/qmisort/blob/master/quick_hybrid.c) :
hybrid quicksort called by **-q** option.  
-A M : change algorithm to entire indirect merge sort.  
[merge_pointer](https://github.com/leorge/qmisort/blob/master/merge_sort.c)
: Indirect merge sort called by **-I m** option.  

The following chart exhibits relative performance in various N.
X axis is log2(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort_hole() at N=2^20=1M is 1.  
![QMsort](https://github.com/leorge/qmisort/wiki/images/hybrid_sort16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/hybrid_sort).  
quick_hybrid is the fastest.

quick_hybrid is secure as quick_random.

    $ N=100000; for s in random.awk nnnn.awk n111.awk n11n.awk n1n1.awk \
    > n1nn.awk nn11.awk nn1n.awk nnn1.awk sorted.awk reverse.awk median3.awk \
    > middle.pl hole_middle.pl valley.awk merge.pl; do src/$s $N | 
    > Debug/Sort -N $N -qC 3 -D 3 -A M -V 1 | tail -1 | 
    > awk -v s=$s 'BEGIN{OFS="\t"}{$1=s;print}' ; done
    random.awk     usec = 56177 call = 100000 compare = 1630296 copy = 1415392
    nnnn.awk       usec = 1393  call = 1      compare = 100002  copy = 4
    n111.awk       usec = 1490  call = 1      compare = 100002  copy = 4
    n11n.awk       usec = 10900 call = 8137   compare = 653715  copy = 68841
    n1n1.awk       usec = 4783  call = 3      compare = 200004  copy = 50012
    n1nn.awk       usec = 2674  call = 2      compare = 200002  copy = 9
    nn11.awk       usec = 3433  call = 3      compare = 200005  copy = 100009
    nn1n.awk       usec = 1677  call = 3      compare = 100003  copy = 8
    nnn1.awk       usec = 2891  call = 2      compare = 187449  copy = 10
    sorted.awk     usec = 30183 call = 100000 compare = 1036945 copy = 709503
    reverse.awk    usec = 27993 call = 100000 compare = 1026653 copy = 807367
    median3.awk    usec = 28346 call = 100000 compare = 1030984 copy = 712036
    middle.pl      usec = 34832 call = 100000 compare = 1229461 copy = 1012015
    hole_middle.pl usec = 33904 call = 100000 compare = 1214349 copy = 997651
    valley.awk     usec = 32868 call = 100000 compare = 1129939 copy = 1008707
    merge.pl       usec = 56660 call = 100000 compare = 1615744 copy = 1414553
The number or comparisons for random data is maximum,
thus there is no problem.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  
[Next] : [Threshold](https://github.com/leorge/qmisort/wiki/Threshold)  