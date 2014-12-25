[Editing now...]  
I suggest to copy an source array and use them alternatively in merge sort.  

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
If size of element is greater than 8 bytes(=`sizeof(void *)`)
then index sorting is better.
I named it **double index merge sort**.  
Procedure of index sorting is.  

1. make an index
1. sort index (pointer sorting)
1. cyclic permutation on the array

Inspection result : N=10000, size of element is 64 bytes.  

    qsort(3)       usec = 32124  call = 0      compare = 1536231  copy = 0
    merge_sort()   usec = 32624  call = 99999  compare = 1536232  copy = 1636231
    imerge_sort()  usec = 31283  call = 99999  compare = 1536232  copy = 100013

qsort(3) : GNU C library  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
double array merge sort  
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
double index merge sort  
This result prove that qsort(3) is merge sort.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)
