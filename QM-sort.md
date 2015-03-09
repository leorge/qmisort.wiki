[Time complexity](https://en.wikipedia.org/wiki/Time_complexity) of
[merge sort](https://en.wikipedia.org/wiki/Merge_sort)
is [*O*](https://en.wikipedia.org/wiki/Big_O_notation)(*n* log*n*)
in the [worst case](https://en.wikipedia.org/wiki/Sorting_algorithm#Comparison_of_algorithms).
This is a **merit** of merge sort,
because time complex of quicksort is *O*(*n*^2) in the worst case.
I suggest to use merge sort in hybrid sorting with quicksort.  
When **`N=2^i`**, it's possible to calculate the number of comparison
in the best and worst cases of merge sort.  
A sorted data is one of the best case, and data is merged as below.

    (0), (1),   (2), (3),   (4), (5),   (6), (7)
    Compare 1 element to 1 element 4 times = 4 = N/2
    (0, 1), (2, 3),   (4, 5), (6, 7)
    Compare 2 elements to 1 element 2 times = 4 = N/2
    (0, 1, 2, 3), (4, 5, 6, 7)
    Compare 4 elements to 1 element 1 times = 4 = N/2
    (0, 1, 2, 3, 4, 5, 6, 7)
Depth is `log2(N)`.
So, the number of comparison is **`log2(N)*N/2`**.  

    $ N=`echo 2^10 | bc`; seq -w 1 $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 199 call = 0    compare = 5120 copy = 0
    merge_sort() usec = 176 call = 1023 compare = 5120 copy = 6143
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort.  
Comparison of qsort(3) is equal to that of merge_sort().
Because qsort(3) is merge sort in most cases.  
Comparisons = log2(N)\*N/2 = 10\*1024/2 = 5120.
The formula is right.
Time complexity is *O*(*n*log(*n*)).  
Note that calls + comparisons = copies,
because block copy of remained sub-array is counted as one copy.  

A worst data is merged as below.

    (7), (3),   (5), (1),   (6), (2),   (4), (0)
    Compare 1 element to 1 element   4 times = (1+1-1)*4 = (2^1-1)*2^2 = 2^3 - 2^2 = N - 2^2
    (3, 7), (1, 5),   (2, 6), (0, 4)
    Compare 2 elements to 2 elements 2 times = (2+2-1)*2 = (2^2-1)*2^1 = 2^3 - 2^1 = N - 2^1
    (1, 3, 5, 7), (0, 2, 4, 6)
    Compare 4 elements to 4 elements 1 times = (4+4-1)*1 = (2^3-1)*2^0 = 2^3 - 2^0 = N - 2^0
    (0, 1, 2, 3, 4, 5, 6, 7)
The number of comparisons is...  

      N*3 - (2^2 + 2^1 + 2^0)
    = N*log2(N) - (N-1)       ---(A)
In another way,
when a sub-array becomes empty,　another sub-array has only one element.
So, amount of remained elements is equal to calls.  
Therefore, copies = comparisons + calls.  

      comparisons
    = copies - calls
    = N*log2(N) - (1+2+4+...+2^(i-1))
    = N*log2(N) - (N-1)
This is same to (A).
Confirm.  

    $ src/merge.pl 10 | Debug/Sort -N 1024 -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 761 call = 0    compare = 9217 copy = 0
    merge_sort() usec = 254 call = 1023 compare = 9217 copy = 10240
[merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
Perl script to generate data for worst case.  
Comparisons = N\*log2(N) - (N-1) = N\*(log2(N) - 1) + 1 = 1024 \* 9 + 1 = 9217.
The formula is right.
Time complexity is *O*(*n*log(*n*)).  

In the case of random data below.  

    $ N=`echo 2^10 | bc`; src/random.awk $N | Debug/Sort -N $N -m2V 1
    arguments : -N 1024 -m2V 1
    qsort(3)     usec = 664 call = 0    compare = 8959  copy = 0
    qsort_log2() usec = 408 call = 641  compare = 10276 copy = 5993
    merge_sort() usec = 316 call = 1023 compare = 8959  copy = 9982

Comparisons of merge_sort() is near to the worst case.
I guess the reason that when a sub-array is empty,
another sub-array has not so many elements.
Comparisons of merge_sort() is less than that of qsort_log2().
This is a **merit** of merge_sort().  
However, copies are more than qsort_log2().
Because probability of copy to comparison is about 0.5 in quicksort.
Therefore, copies are less than comparisons of quick_log2().
whereas, copies of merge_sort() are comparisons + calls.
Therefore, copies are more than comparisons of merge_sort().
This is a **demerits** of merge sort.  

Space complexity *O*(*n*) is a 
[issue](https://en.wikipedia.org/wiki/Merge_sort#Variants)
of simple merge sort.
For example,
[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
is an optimized merge sort written by
[Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne),
that copies an source array and use them alternately.

    A : (4, 3, 2, 1)        Source array A

    A : (4, 3, 2, 1)        Copy and divide A to B
    B : (4, 3), (2, 1)

    A : (4), (3), (2), (1)
    B : (4, 3), (2, 1)      Divide B to A

    A : (4), (3), (2), (1)  Merge A to B
    B : (3, 4), (1, 2)      

    A : (1, 2, 3, 4)        
    B : (3, 4), (1, 2)      Merge B to A

    A : (1, 2, 3, 4)        Discard B
Note that, division change no element.  
Space complexity of quicksort is *O*(log(*n*)).
This is another **demerit** of merge sort.  

qsort_log2() and merge_sort() are complementary to each other.
Therefore, hybrid sorting of them is a good idea.
When a depth of recursion call is reached to 1/3,
quicksort is changed to merge sort.
Then, number of element **X** passed to a recursive function is decreased to **N^(2/3)**.
Because...  

    X = N / 2^d   (d:depth)
    2^d = N / X
    d = log2(N / X)
    Here, d = log2(N) / 3   in this hybrid sorting
    log2(N) / 3 = log2(N) - log2(X)
    log2(N) = 3log2(N) - 3log2(X)
    3log2(X) = 2log2(N)
    X^3 = N^2
    X = N^(2/3)
Therefore, space complexity of merge sort is reduced to ***O*(*n*^(2/3))**.
When N is 2^15=32768, merge sort begin at n < 2^10(=1024).
The issue of space complexity is solved in this hybrid sorting.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2maV 1 -A a -P 3
    arguments : -N 100000 -2maV 1 -A a -P 3
    qsort(3)     usec = 53222 call = 0      compare = 1536328 copy = 0
    qsort_log2() usec = 60170 call = 62399  compare = 1719579 copy = 906191
    merge_sort() usec = 65840 call = 99999  compare = 1536328 copy = 1636327
    array_sort() usec = 56941 call = 100000 compare = 1611996 copy = 1316226
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c)
: Array sorting of hybrid of quicksort and merge sort.
Actually, N^(2/3) is used to change algorithm.  
Comparisons of array_sort() is reduced from qsort_log2().
Copies of array_sort() is reduced from merge_sort().
array_sort() is faster than them at a glance.
**QM sort** is an abbreviation of **Q**uick sort and **M**erge **sort**.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] :  [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c) :
Hybrid sorting of quicksort and merge sort.  