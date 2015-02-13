[Time complexity](https://en.wikipedia.org/wiki/Time_complexity)
of [merge sort](https://en.wikipedia.org/wiki/Merge_sort)
in a worst case is
[*O*(*n* log*n*)](https://en.wikipedia.org/wiki/Sorting_algorithm#Comparison_of_algorithms).
[merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl)
generate data for worst case.  

    $ src/merge.pl 3 | xargs echo
    7 3 5 1 6 2 4 0

Data is merged as below.

    (7), (3), (5), (1), (6), (2), (4), (0)
    (3, 7), (1, 5), (2, 6), (0, 4)
    (1, 3, 5, 7), (0, 2, 4, 6)
    (0, 1, 2, 3, 4, 5, 6, 7)
All of elements are compared in every merge,
and copied one by one.  
Try merge sort in N=2^10.

    $ src/merge.pl 10 | Debug/Sort -N 1024 -mV 1    
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 812   call = 0    compare = 9217 copy = 0
    merge_sort() usec = 280   call = 1023 compare = 9217 copy = 10240
qsort(3) : GNU C library.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort.  
Copies are just *n*log2(*n*)=1024*10.
Comparisons = Copies - calls.  

Compare in a case of random data.  

    $ N=1024; src/random.awk $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 1161 call = 0    compare = 8955 copy = 0
    merge_sort() usec = 376  call = 1023 compare = 8955 copy = 9978
Comparisons and copies in a worst case is not so much than a random case.  
However, space complexity *O*(*n*) is a **weak point** of merge sort.
Space complexity of qsort_log2() is *O*(log*n*).  
[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
is an optimized merge sort written by
[Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne),
that copies an source array and use them alternatively.
merge_sort() uses this method.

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
Compare merge sort to quicksort.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mV 1 | tee tmp$$
    arguments : -N 100000 -2mV 1
    qsort(3)     usec = 55411 call = 0     compare = 1536304 copy = 0
    qsort_log2() usec = 55158 call = 62470 compare = 1685698 copy = 913125
    merge_sort() usec = 58030 call = 99999 compare = 1536304 copy = 1636303
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) : 
Pivot is median of log2(N) elements.  
Comparisons is same to qsort(3).
i.e. qsort(3) is a merge sort.
Comparisons is less 10% than qsort_log2().
However, copies are much than qsort_log2().
Because probability of copy to comparison is 0.5 in quicksort.
Copies of merge_sort() are comparisons + calls,
This is another **weak point** of merge sort.  
qsort_log2() and merge_sort() are complementary to each other.
Therefore, hybrid sorting of them is a good idea.
When a depth of recursion call is reached to 1/3,
quicksort is changed to merge sort.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2maV 1 -A a -P 3 | tee tmp$$
    arguments : -N 100000 -2maV 1 -A a -P 3
    qsort(3)     usec = 53222 call = 0      compare = 1536328 copy = 0
    qsort_log2() usec = 60170 call = 62399  compare = 1719579 copy = 906191
    merge_sort() usec = 65840 call = 99999  compare = 1536328 copy = 1636327
    array_sort() usec = 56941 call = 100000 compare = 1611996 copy = 1316226
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c)
: hybrid sorting of quicksort and merge sort.  
Comparisons and copies of array_sort() are both between qsort_log2() and merge_sort().
array_sort() is faster than them at a glance.
**QM sort** is an abbreviation of **Q**uick sort and **M**erge **sort**.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] :  [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)