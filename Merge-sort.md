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
Index sorting is better if size of element is larger than sizeof(void\*).
It use 2 indexes,
and I named it **double index merge sort**.  
Procedure of
[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
is  

1. make an index
1. sort index (pointer sorting)
1. cyclic permutation on the array

Inspection result : N=10000 size of element = 64  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mMV 1 -Z 64
    arguments : -N 100000 -2mMV 1 -Z 64
    qsort(3)      usec = 55182 call = 0     compare = 1536448 copy = 0
    qsort_log2()  usec = 48161 call = 62347 compare = 1682183 copy = 911558
    merge_sort()  usec = 50702 call = 99999 compare = 1536448 copy = 1636447
    imerge_sort() usec = 53879 call = 99999 compare = 1536448 copy = 100011
qsort(3) : GNU C library. Merge sort.  
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) : 
Pivot is median of log2(N) elements while N>8.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort  
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
double index merge sort  
Comparisons of merge sort is smaller than qsort_log2().
However, copies of merge sort is larger than qsort_log2().
Because probability of copy to comparison is 0.5 in quicksort.
Copies of merge_sort() is comparisons + calls,
because when a sub array is empty,
remained sub array is copied.  
Copies of imerge_sort() is approximately N.  
![Graph of 64 bytes/element](https://drive.google.com/file/d/0B_IvYEfKwARVTF92T3JFOUxWQms/view?usp=sharing)



***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)