[**Writing now**]  
[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  
Procedure of it is below.

1. make an index
1. sort index (pointer sorting)
1. reorder array with cyclic permutation

For example.  

    ( a,  c,  d,  b)      Initial array.
    [&a, &c, &d, &b]      Make a index.
    [&a, &b, &c, &d]      Sort the index.
    ( a,  c,  d,  b)      Pick up 1st index '&a' that points 1st element.
                          Do nothing.
    ( a,  -,  d,  b) {c}  Pick up 2nd index '&b' that point 4th element.
                          Remove 2nd element 'c' from array to a stock yard.
    ( a,  b,  d,  -) {c}  Move 4th element 'b' to 2nd position.
    ( a,  b,  -,  d) {c}  4th index '&d' points 3rd element,
                          Move 3rd element 'd' to 4th position.
    ( a,  b,  c,  d)      3rd index '&c' points 2nd element.
                          That is the pick up position.
                          Restore saved 'b' to 2nd position.
    ( a,  b,  c,  d)      Pick up 3rd index '&c' that points 3rd element.
                          Do nothing.
    ( a,  b,  c,  d)      Pick up 4th index '&d' that points 4th element.
                          Do nothing.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  

Merge sort in array_sort() can be changed to index sorting with `-A m -P m` option.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mMaqV 1 -A m -X m -P m
    arguments : -N 100000 -2mMaqV 1 -A m -X m -P m
    qsort(3)      usec = 50099 call = 0      compare = 1536455 copy = 0
    qsort_log2()  usec = 54947 call = 62298  compare = 1686801 copy = 909883
    merge_sort()  usec = 61220 call = 99999  compare = 1536455 copy = 1636454
    imerge_sort() usec = 60963 call = 99999  compare = 1536455 copy = 100018
    array_sort()  usec = 51350 call = 100758 compare = 1575644 copy = 400034
    index_sort()  usec = 58813 call = 100758 compare = 1575644 copy = 100010
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
index sorting of 
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c)  
[index_sort()](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
index sorting of 
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c)  
Copies of array_sort() have become to be less than qsort_log2().
cf. [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort).  
Copies of imerge_sort() and index_sort() are reduced to nearly N.  

The following graphs are accurate elapsed time in various element size and N.
X axis is log(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) in 16 bytes/element and N=2^20(=1Mega) is 1.  
![index16](https://github.com/leorge/qmisort/wiki/images/index16.png)  
![index64](https://github.com/leorge/qmisort/wiki/images/index64.png)  
![index256](https://github.com/leorge/qmisort/wiki/images/index256.png)  
![index1024](https://github.com/leorge/qmisort/wiki/images/index1024.png)  
Data in text :
[16](https://github.com/leorge/qmisort/wiki/text/index16)
, [64](https://github.com/leorge/qmisort/wiki/text/index64)
, [256, 1024](https://github.com/leorge/qmisort/wiki/text/index1024)
bytes/element  
merge_sort() is impractical for large element.  
Index sortings(imerge_sort and index_sort) have a steep slope
when **N > 2^18** in **16** bytes/element,
and when **N > 2^17** in **64** bytes/element.
My PC has 9MiB cache memory and sizeof(void \*) is 8
then log2(9\*1024\*1024/(**16**+8))=**18.58**,
and log2(9\*1024\*1024/(**64**+8))=**17.00**.
Therefore, I guess when all of data can't stay in cache memory,
memory stall encountered.  
Array sorting (merge_sort, qsort_med3, qsort_log2 and array_sort)
have no influence of memory stall,
because partition is reduced to be small enough for cache memory after several division.  
qsort(3) behave as array sorting when 16 bytes/element,
as index sorting when 64 and more bytes/element.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] :  [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)