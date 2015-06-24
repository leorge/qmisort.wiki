Index is an array of pointers in C language.
A pointer is a memory address of variable,
array element,
base address of array,
entry point of a function
and so on.
Memory access with a pointer is faster than array indexing A[x],
because the calculation is required before memory access as below.

    A[x] = base_address_of_array + element_size * offset_x
Copy of array element by memcpy(3) is slower than pointer operation.
Because memcpy(3) is a subroutine that requires several or many CPU instructions.
On the contrary, pointer operation is one CPU instruction.

[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -mMD 1
    arguments : -N 100000 -mMD 1
    qsort(3)      usec = 56249 call = 0     compare = 1536150 copy = 0
    merge_sort()  usec = 55292 call = 99999 compare = 1536150 copy = 1636149
    imerge_sort() usec = 52769 call = 99999 compare = 1536150 copy = 100011
[merge_sort](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
Array sorting of merge sort.  
[imerge_sort](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Index sorting of merge sort.  

Copies in imerge_sort() is N(100000) + 11.

Procedure of index sorting is below.  

1. Make an index
1. Sort index (pointer sorting)
1. Reorder array with **cyclic permutation**
1. Discard the index

Example of cyclic permutation is below.  

    ( a,  c,  d,  b)      Initial array.
    [&a, &c, &d, &b]      Make an index.
    [&a, &b, &c, &d]      Sort the index.
    ( a,  c,  d,  b)      Pick up 1st index '&a' that points 1st element.
                          'a' doesn't have to move. Do nothing.
    ( a,  -,  d,  b) {c}  Pick up 2nd index '&b' that point 4th element.
                          Remove 2nd element 'c' from array to a stock yard.
    ( a,  b,  d,  -) {c}  Move 4th element 'b' to 2nd position.
    ( a,  b,  -,  d) {c}  4th index '&d' points 3rd element,
                          Move 3rd element 'd' to 4th position.
    ( a,  b,  c,  d)      3rd index '&c' points 2nd element.
                          That is the picked up position.
                          Restore saved 'b' to 2nd position.
    ( a,  b,  c,  d)      Pick up 3rd index '&c' that points 3rd element.
                          Do nothing.
    ( a,  b,  c,  d)      Pick up 4th index '&d' that points 4th element.
                          Do nothing.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  
<!--
index_sort() is an index sorting of QM sort.
The following charts exhibits performance in various boundary size **B**
to change scheme from Quicksort to merge sort.
Y axis is normalized **elapsed time / *n*log(*n*)**,
where average elapsed time of qsort_hole() is 1.  
![indexB21](https://github.com/leorge/qmisort/wiki/images/indexB21.png)  
![indexB15](https://github.com/leorge/qmisort/wiki/images/indexB15.png)  
Raw data : [N=2^21](https://github.com/leorge/qmisort/wiki/text/indexB21),
[N=2^15](https://github.com/leorge/qmisort/wiki/text/indexB15)  
index_sort() is slower than imerge_sort().
Thus, imerge_sort() is better. 
-->
hybrid_index() is an index sorting of QM sort.
The following charts exhibits performance in various element size and N
to compare array sorting and index sorting.
Only imerge_sort() is index sorting.
Y axis is normalized **elapsed time / *n*log(*n*)** where value of qsort(3) at N=2^20 is 1.  
![eval16](https://github.com/leorge/qmisort/wiki/images/eval16.png)  
imerge_sort() rises if N > 2^18.
merge_sort() is slower than other array sorting algorithms.  
![eval64](https://github.com/leorge/qmisort/wiki/images/eval64.png)  
imerge_sort() rises if N > 2^17.
merge_sort() is slower than other array sorting algorithms.  
![eval256](https://github.com/leorge/qmisort/wiki/images/eval256.png)  
merge_sort() is slower than other array sorting algorithms.
![eval1024](https://github.com/leorge/qmisort/wiki/images/eval1024.png)  
Raw data : [here](https://github.com/leorge/qmisort/wiki/text/eval1024).  

imerge_sort() is faster than other array sorting algorithms.  
qsort(3) is also index sorting of merge sort in this case.  
merge_sort() becomes slow as N becomes big,
because copies in merge_sort() is more than other sorting algorithm.
I think that merge sort should be index sorting in C language.  

Index sorting are faster than array sorting when the size of element is greater than 256 bytes.
This is a merit of index sorting.
However,
imerge_sort() rises
when **N > 2^18** in **16** bytes/element,
and when **N > 2^17** in **64** bytes/element.
This is a demerit of index sorting.
Size of cache memory cause this phenomenon.
My PC has 9MiB and sizeof(void \*) is 8;
log2(9\*1024\*1024/(**16**+8))=**18.58**,
and log2(9\*1024\*1024/(**64**+8))=**17.00**.
I guess when all of data can't stay in cache memory,
memory stall comes up.
Array sorting is flat while element size is small,
because partition is decreased to be small enough for cache memory after several divisions.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  