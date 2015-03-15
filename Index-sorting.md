[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N, and used in qsort(3).  
Procedure is

1. Make an index
1. Sort index (pointer sorting)
1. Reorder array with **cyclic permutation**
1. Discard the index

For example.  

    ( a,  c,  d,  b)      Initial array.
    [&a, &c, &d, &b]      Make an index.
    [&a, &b, &c, &d]      Sort the index.
    ( a,  c,  d,  b)      Pick up 1st index '&a' that points 1st element.
                          Do nothing.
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
Merge sort in array_sort() can be replaced to index sorting with `-A m -P m` option.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2maV 1 -A m -P m
    arguments : -N 100000 -2maV 1
    qsort(3)     usec = 49777 call = 0      compare = 1536107 copy = 0
    qsort_log2() usec = 54602 call = 62104  compare = 1677694 copy = 911211
    merge_sort() usec = 59859 call = 99999  compare = 1536107 copy = 1636106
    array_sort() usec = 53786 call = 100074 compare = 1572550 copy = 401993
Copies are reduced than qsort_log2().  

The following charts exhibits accurate elapsed time of array sortings in various element size and N.
X axis is log(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) in 16 bytes/element and N=2^20(=1Mega) is 1.  
![Array16](https://github.com/leorge/qmisort/wiki/images/Array16.png)  
array_sort() is the fastest.
All of series seem convergent,
nevertheless difference is increased.
The followings table is a partial
[data](https://github.com/leorge/qmisort/wiki/text/array16)
in 16 bytes/element.  

    size=16    20     21     22      23      24      25       26
    qsort      314508 668521 1397363 2933196 6164852 12769360 26371823
    qsort_med3 326628 681317 1443684 3008520 6292850 13051938 27035865
    qsort_log2 324744 683406 1421324 2982624 6205506 12900665 26882900
    merge_sort 314822 659250 1366934 2866692 6005558 12455844 25990553
    array_sort 277409 585682 1225370 2596246 5461343 11499694 24094550
Differences in 2^26 elements are greater than a processing time in 2^20.  
Note that the **ratio** is explicit whereas the difference is implicit in each N.  
![Array64](https://github.com/leorge/qmisort/wiki/images/Array64.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/array64).  
qsort(3) is arised.
It is mentioned later.  
![Array1024](https://github.com/leorge/qmisort/wiki/images/Array1024.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/array1024).  
merge_sort() is too slow.
Because copies in merge_sort() is more than Quicksorts.  
array_sort() is the fastest in every array sortings.
However, qsort(3) is faster than array_sort(),
because qsort(3) is entire index sorting of merge sort.  

![Diff16](https://github.com/leorge/qmisort/wiki/images/Diff16.png)  
Data in 16 bytes/element is [here](https://github.com/leorge/qmisort/wiki/text/diff16).  
**qsort** is an array sorting,
passes a continuous data array to qsort(3).
[**iqsort**](https://github.com/leorge/qmisort/blob/master/index.c)
is an index sorting.
**pqsort** is a pointer sorting.
**`iqsort - pqsort`** is indexing and reordering time.
rate is **`(iqsort - pqsort) / iqsort`**.  
![Diff64](https://github.com/leorge/qmisort/wiki/images/Diff64.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/diff64).  
![Diff1024](https://github.com/leorge/qmisort/wiki/images/Diff1024.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/diff1024).  
qsort(3) behave as an array sorting when 16 bytes/element,
as an index sorting when 64 bytes/element and more.  
Index sorting and pointer sorting have a slope.
It is mentioned later.  

Merge sort in array_sort() can be replaced to index sorting with `-A m -P m` option,
and `-X m` option for pointer_sort().   

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -32mGaQV 1 -A m -X m -P m
    arguments : -N 100000 -32mGaQV 1 -A m -X m -P m
    qsort(3)         usec = 62509 call = 0      compare = 1536295 copy = 0
    qsort_med3()     usec = 62534 call = 63410  compare = 1992675 copy = 1358814
    qsort_log2()     usec = 54696 call = 62260  compare = 1680972 copy = 909921
    merge_sort()     usec = 58439 call = 99999  compare = 1536295 copy = 1636294
    merge_pointer(*) usec = 52390 call = 99999  compare = 1536295 copy = 100015
    array_sort()     usec = 54691 call = 100726 compare = 1572553 copy = 396214
    pointer_sort(*)  usec = 51197 call = 100726 compare = 1572553 copy = 100010
[merge_pointer(\*)](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
pointer sorting of 
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c)  
[pointer_sort(\*)](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
pointer sorting of 
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c)  
Copies in array_sort() are reduced than qsort_log2().
Copies in merge_pointer() and pointer_sort() are reduced to nearly N.
array_sort() is the fastest at a glance.  

The following charts are accurate elapsed time of them.  
![index16](https://github.com/leorge/qmisort/wiki/images/index16.png)  
![index64](https://github.com/leorge/qmisort/wiki/images/index64.png)  
![index256](https://github.com/leorge/qmisort/wiki/images/index256.png)  
![index1024](https://github.com/leorge/qmisort/wiki/images/index1024.png)  
Data is here :
[16](https://github.com/leorge/qmisort/wiki/text/index16)
, [64](https://github.com/leorge/qmisort/wiki/text/index64)
, [256 and 1024](https://github.com/leorge/qmisort/wiki/text/index1024)
bytes/element  
merge_sort() is impractical for large element.  
Index sorting and pointer sorting have a slope.
when **N > 2^18** in **16** bytes/element,
and when **N > 2^17** in **64** bytes/element.
My PC has 9MiB cache memory and sizeof(void \*) is 8
then log2(9\*1024\*1024/(**16**+8))=**18.58**,
and log2(9\*1024\*1024/(**64**+8))=**17.00**.
Therefore, I guess when all of data can't stay in cache memory,
memory stall comes up,
then slopes appear.  
Array sorting have no slope while element size is small.
Because partition is decreased to be small enough for cache memory after several divisions.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] : [Measurement](https://github.com/leorge/qmisort/wiki/Measurement)  