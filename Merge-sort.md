[Writing now...]  
I suggest to copy an source array and use them alternatively in merge sort.  

    A : (4, 3, 2, 1)        Source array A

    A : (4, 3, 2, 1)
    B : (4, 3), (2, 1)      Copy A and divide to B

    A : (4), (3), (2), (1)  Divide B to A
    B : (4, 3), (2, 1)

    A : (4), (3), (2), (1)  
    B : (3, 4), (1, 2)      Merge A to B

    A : (1, 2, 3, 4)        Merge B to A
    B : (3, 4), (1, 2)
I named this **double array merge sort**.
If size of element is greater than 8 byte(=`sizeof(void *)`)
then index sorting is better.
I named this **double index merge sort**.  
Procedure of index sorting is.  

1. make an index
2. sort index (pointer sorting)
3. reorder array with index  
The following result is N=10000 and size of element is 64 bytes.  

     qsort(3)        usec = 58879    call = 0        compare = 1536328       copy = 0
     merge_sort()    usec = 54831    call = 99999    compare = 1536322       copy = 1636321
     imerge_sort()   usec = 57913    call = 99999    compare = 1536322       copy = 100009




***
[Up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : 
