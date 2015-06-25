[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -axV 3 -L 1 -D 1
    arguments : -N 100000 -axV 3 -L 1 -D 1
    qsort(3)       usec = 49236 call = 0     compare = 1536332 copy = 0
    hybrid_array() usec = 51358 call = 57419 compare = 1906244 copy = 884178
    hybrid_index() usec = 75381 call = 57140 compare = 1929809 copy = 100007
hybrid_index() is an index sorting of entire quick sort by -L 1 option.
That chooses a median of random 3 elements as a pivot.
<!-- 100007 copies is nearly to N (=100000).-->

[Index](https://en.wikipedia.org/wiki/Index#Computer_science)
is an array of pointers in C language.
A [pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))
holds a memory address of a variable,
an array element,
base address of an array,
entry point of a function
and so on.
Therefore,
CPU instructions to access with a pointer \*p is fewer than array indexing A[x].
To access A[x],
memory address is calculated as below.
A pointer holds the result of it.  

    base_address_of_array+element_size\*offset_x.  

Procedure of index sorting is below.  

1. Make an index
1. Sort index (pointer sorting)
1. Reorder array with **cyclic permutation**
1. Discard the index

Example of index sorting is below.  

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
                          Thus, restore saved 'b' to 2nd position.
    ( a,  b,  c,  d)      Pick up 3rd index '&c' that points 3rd element.
                          Do nothing.
    ( a,  b,  c,  d)      Pick up 4th index '&d' that points 4th element.
                          Do nothing.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  

The following charts exhibits performance in various element size and N
to compare array sorting and index sorting.
Y axis is normalized **elapsed time / *n*log(*n*)** where value of qsort(3) at N=2^20 is 1.  
![index16](https://github.com/leorge/qmisort/wiki/images/index16.png)  
imerge_sort() rises if N > 2^18.
merge_sort() is slower than other array sorting algorithms.  
![index64](https://github.com/leorge/qmisort/wiki/images/index64.png)  
imerge_sort() rises if N > 2^17.
merge_sort() is slower than other array sorting algorithms.  
![index256](https://github.com/leorge/qmisort/wiki/images/index256.png)  
merge_sort() is slower than other array sorting algorithms.
![index1024](https://github.com/leorge/qmisort/wiki/images/index1024.png)  
Raw data : [here](https://github.com/leorge/qmisort/wiki/text/index).  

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
[Prev] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)  
[Next] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  