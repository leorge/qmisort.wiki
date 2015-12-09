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

Simple merge sort divides an array to 2 half sub-arrays recursively until a sub-array contains 1 element,
then merges back divided two sub-arrays choosing lesser element of them iteratively.
As a result, the merged array is sorted.  
Merge sort duplicates source array and uses them alternately as below.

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
Merge sort has 2 **advantages** over quicksort.
The number of comparisons in merge sort is less than in quicksort,
and the fall of performance is small for the worst data.

The following list exhibits the numbers of times for random data.

    $ N=16384; src/random.awk $N | Debug/Sort -N $N -mrqC 3 -D 3 -A M -l 8 -V 1
    arguments : -N 16384 -mrqC 3 -D 3 -A M -l 8 -V 1
    qsort(3)       usec = 16124 call = 0     compare = 208591 copy = 0
    merge_sort()   usec = 7565  call = 16383 compare = 208591 copy = 224974
    quick_random() usec = 7295  call = 10163 compare = 245445 copy = 125728
    quick_hybrid() usec = 10414 call = 16384 compare = 208982 copy = 28508
> [merge_sort](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort called by **-m** option.  
-C 3 : Choose median of 3 elements as a pivot.  
[quick_hybrid](https://github.com/leorge/qmisort/blob/master/quick_hybrid.c) : 
Hybrid sort of quicksort called by **-q** option.
indirect merge sort is called by **-A M** option.  

The number of comparisons in merge_sort() is the least,
and about **15%** less than quick_random().  

To evaluate the worst case, evaluate the best case first.
Sorted data is the best sequence for merge sort.

    $ N=16384; src/sorted.awk $N | Debug/Sort -N $N  -mrqC 3 -D 3 -A M -l 8 -V 1
    arguments : -N 16384 -mrqC 3 -D 3 -A M -l 8 -V 1
    qsort(3)       usec = 2851 call = 0     compare = 114688 copy = 0
    merge_sort()   usec = 3524 call = 16383 compare = 114688 copy = 131071
    quick_random() usec = 4612 call = 9544  compare = 206332 copy = 35471
    quick_hybrid() usec = 3336 call = 16384 compare = 125894 copy = 8
The number of comparisons is roughly half for random data sequence,
because every comparison moves an element in a sub-array of smaller data side,
and another sub-array is merged by block-copy without comparison.  
On the contrary in the worst case,
only one element is left in a sub-array when another sub-array empties.  
The following list exhibits the worst case for merge sort.

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=16384; src/merge.pl $N | Debug/Sort -N $N -mV 1
    arguments : -N 16384 -mV 1
    qsort(3)     usec = 9049 call = 0     compare = 212993 copy = 0
    merge_sort() usec = 6696 call = 16383 compare = 212993 copy = 229376
> [merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
perl script to generate data sequence to maximize the number of comparisons.  

The number of comparisons in the worst case is **2%** more than a random data: 212993/208591=1.02.
Thus dependency to the sequence of data is small.  

However, simple merge sort has 2 **disadvantages** over quicksort:
Space Complexity and the number of copies.  
Duplication of source array causes time complexity *O*(*n*).  

The number of copies in merge_sort() is the added number of comparisons and calls
(16383 + 208591 = 224974),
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