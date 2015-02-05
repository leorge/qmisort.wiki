[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
copies an source array and use them alternatively,
written by [Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne).
It copies a source array to another array and use them alternatively.    

    A : (4, 3, 2, 1)        Source array A

    A : (4, 3, 2, 1)
    B : (4, 3), (2, 1)      Copy and divide A to B

    A : (4), (3), (2), (1)  Divide B to A
    B : (4, 3), (2, 1)

    A : (4), (3), (2), (1)  
    B : (3, 4), (1, 2)      Merge A to B

    A : (1, 2, 3, 4)        Merge B to A
    B : (3, 4), (1, 2)

    A : (1, 2, 3, 4)        Discard B
I think that B is the smallest working space.
I named this **double array merge sort**.
Index sorting is better if size of element is bigger than sizeof(void\*).
I named it **double index merge sort**.  
Procedure of
[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
is  

1. make an index
1. sort index (pointer sorting)
1. cyclic permutation on the array (approximately N copies)

Inspection result : N=10000  

    qsort(3)      usec = 55579 call = 0     compare = 1536591 copy = 0
    qsort_log2()  usec = 53241 call = 62265 compare = 1683163 copy = 910355
    merge_sort()  usec = 57482 call = 99999 compare = 1536591 copy = 1636590
    imerge_sort() usec = 51064 call = 99999 compare = 1536591 copy = 100008
qsort(3) : GNU C library. Merge sort.  
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) : 
Pivot is median of log2(N) elements while N>8.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
double array merge sort  
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
double index merge sort  
Comparisons and copies of array_sort() are smaller than qsort_log2().
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)