[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
copies an source array and use them alternatively,
written by [Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne).
It copies a source array to another array and use them alternatively.    

    A : (4, 3, 2, 1)        Source array A

    A : (4, 3, 2, 1)
    B : (4, 3), (2, 1)      Divide A to B

    A : (4), (3), (2), (1)  Divide B to A
    B : (4, 3), (2, 1)

    A : (4), (3), (2), (1)  
    B : (3, 4), (1, 2)      Merge A to B

    A : (1, 2, 3, 4)        Merge B to A
    B : (3, 4), (1, 2)
I think that B is the smallest working space.
I named this **double array merge sort**.
Index sorting is better.
I named it **double index merge sort**.  
Procedure of
[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
is  

1. make an index
1. sort index (pointer sorting)
1. cyclic permutation on the array (approximately N copies)

Inspection result : N=10000  

    qsort(3)       usec = 35909  call = 0       compare = 1536690  copy = 0
    qsort_log2()   usec = 32662  call = 62264   compare = 1690207  copy = 909219
    merge_sort()   usec = 35163  call = 99999   compare = 1536695  copy = 1636694
    imerge_sort()  usec = 34738  call = 99999   compare = 1536695  copy = 100011
    array_sort()   usec = 32491  call = 100754  compare = 1581420  copy = 398620

qsort(3) : GNU C library. Merge sort.  
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) : 
Pivot is median of log2(N) elements while N>8.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
double array merge sort  
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
double index merge sort  
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c) :
**Hybrid sorting** of quicksort and double index merge sort.  
Comparisons and copies of array_sort() are smaller than qsort_log2(),
and array_sort() is the fastest.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)