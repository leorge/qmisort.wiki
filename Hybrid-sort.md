[**Editing now**]  
Quicksort decrease efficiency when N becomes small as below if a pivot is median of several elements.
The following table exhibits the rate of division.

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
> -C l : Choose the median of log2(N) elements as a pivot.  
-l 8 : cut-off number to change algorithm for small N.  

While N is large, the rate gathers to the center by choice of median.
However, when N becomes small, the rate spreads.  
I suggest to switch algorithm from quicksort to **indirect
[merge sort](https://en.wikipedia.org/wiki/Merge_sort)**
when N becomes small.

Merge sort divides an array to 2 half sub-array recursively until a sub-array contains 1 element,
then merges back divided two sub-arrays choosing lesser element of them iteratively.
As a result, the merged array is sorted.  
Simple merge sort duplicates source array and uses them alternately as below.

    A : (c, d, b, a)      Source array A.

    A : (c, d, b, a)      Duplicate and divide A to B.
    B : (c, d), (b, a)

    A : (c), (d), (b, a)
    B : (c, d), (b, a)    Divide (c, d) in B to A.

    A : (c), (d), (b, a)  Move (c) in A to B,
    B : (c, d), (b, a)    append (d) in A to B.

    A : (-, -), (b), (a)
    B : (c, d), (b, a)    Divide (b, a) in B to A.

    A : (-, -), (b), (a)  Move (a) in A to B,
    B : (c, d), (a, b)    append (b) in A to B.

    A : (-, -, -, -)      Move (a) in B to A,
    B : (c, d), (a, b)    append (b), (c, d) in B to A.

    A : (a, b, c, d)      Discard B.
Merge sort has 2 advantages over quicksort.
The number of comparisons in merge sort is less than in quicksort,
and the increase of it against the worst data sequence is small.

The following list exhibits the numbers of times.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -mrqC 3 -D 3 -A M -l 8 -V 1
    arguments : -N 10000 -mrqC 3 -D 3 -A M -l 8 -V 1
    qsort(3)       usec = 8893 call = 0     compare = 120417 copy = 0
    merge_sort()   usec = 4716 call = 9999  compare = 120417 copy = 130416
    quick_random() usec = 4648 call = 6247  compare = 139147 copy = 73943
    quick_hybrid() usec = 4602 call = 10000 compare = 120447 copy = 15032
> [merge_sort](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort called by **-m** option.  
-C 3 : Choose median of 3 elements as a pivot.  
[quick_hybrid](https://github.com/leorge/qmisort/blob/master/quick_hybrid.c) : 
Hybrid sort of quicksort called by **-q** option.
indirect merge sort is called by **-A M** option.  

The number of comparisons in merge_sort() is the least,
and about **15%** less than quick_random().  

To evaluate the worst case, evaluate the best case first.
The sorted data is the best sequence for merge sort.

    $ N=10000; seq -w 0 `echo $N-1 | bc` | Debug/Sort -N $N  -mrqC 3 -D 3 -A M -l 8 -V 1
    arguments : -N 10000 -mrqC 3 -D 3 -A M -l 8 -V 1
    qsort(3)       usec = 1693 call = 0     compare = 64608  copy = 0
    merge_sort()   usec = 2129 call = 9999  compare = 64608  copy = 74607
    quick_random() usec = 2660 call = 5763  compare = 119673 copy = 21525
    quick_hybrid() usec = 1732 call = 10000 compare = 70368  copy = 4
The number of comparisons is roughly half against random data sequence,
because a sub-array of larger data is merged by block copy
when another sub-array of smaller data empties.





Thus, dependency to the sequence of data is small in merge sort.  

If a single element is left in every merging,
the number of comparisons is maximum.

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=`echo 2^10 | bc`; src/merge.pl $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 470   call = 0    compare = 9217 copy = 0
    merge_sort() usec = 272   call = 1023 compare = 9217 copy = 10240
> [merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
perl script to generate data to maximize the number of comparisons.  

The number of copies is *N*log2(*N*): 1024 \* 10 = 10240.
The number of comparison = 10240 - (N-1) = 9217.  

The number of comparison for random data in average is below.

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
The number of comparisons in the worst case is 3% more than in a random data: 9217/8953=1.03.
Thus dependency to the sequence of data is small.  




Thus, space complexity is ***O*(*N*)**.


The number of copies in merge_sort() is the added number of comparisons and calls
(9999 + 120417 = 130416),
because an element moves after comparison,
and when one of sub-array empties
a chunk of remained elements appends to the merged array without comparison in every call.
The number of calls is N-1,
because every recursive call inserts a gap between 2 sub-arrays,
and finally a source array is divided into individual elements
and N-1 gaps are inserted.  
In quicksort, probability to copy after comparison is 0.5,
thus the number of copies is about half of comparisons.  
Therefore the number of copies in quick_random() is about half of merge_sort().  

This is the reason why quicksort is faster than merge sort usually.
For example, my
[QuickHole](https://github.com/leorge/JavaSort/blob/master/src/com/github/leorge/sort/QuickHole.java)
and
[QuickRandom](https://github.com/leorge/JavaSort/blob/master/src/com/github/leorge/sort/QuickRandom.java)
written in
[java](https://github.com/leorge/JavaSort)
is faster than the library
[java.util.Arrays](http://grepcode.com/file/repository.grepcode.com/java/root/jdk/openjdk/7u40-b43/java/util/Arrays.java?av=f).sort(Object [ ]) called in
[QuickLib](https://github.com/leorge/JavaSort/blob/master/src/com/github/leorge/sort/QsortLib.java).
The library is
[ComparableTimSort](http://grepcode.com/file/repository.grepcode.com/java/root/jdk/openjdk/7u40-b43/java/util/ComparableTimSort.java#ComparableTimSort.sort%28java.lang.Object%5B%5D%29)
which is hybrid sort of merge sort and insertion sort.  
The following chart exhibits the relative performances of them.
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where the elapsed time of QuickHole at N=2^20=1M is 1.  
![Java](https://github.com/leorge/JavaSort/blob/master/performance.png)  
> [data](https://github.com/leorge/JavaSort/blob/master/compare.sh)

and the number of copies in quick_hybrid() is the least.  
Because the number of comparisons in merge sort is about 10% less than in quicksort as below,
and dependency of merge sort to the sequence of data is small,
however a simple merge sort requires large work space if N is large,
and the number of copies in merge sort is about 2 times in quicksort as below.
Disadvantages of merge sort are reduced in
[indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
and in small N.  



The following chart exhibits relative performance in various N.
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort_hole() at N=2^20=1M is 1.  
X axis is log2(n).  
![QMsort](https://github.com/leorge/qmisort/wiki/images/hybrid_sort16.png)  
> merge_pointer : Indirect merge sort called by **-I m** option.  
[Data](https://github.com/leorge/qmisort/wiki/text/hybrid_sort).  

quick_hybrid is the fastest.
Behavior of merge_pointer is a typical pattern of
[indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort).
merge_sort is the slowest because of the number of copies.
Thus, 

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  
[Next] : [Threshold](https://github.com/leorge/qmisort/wiki/Threshold)  