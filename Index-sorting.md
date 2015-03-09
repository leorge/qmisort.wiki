[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  
Procedure of it is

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

Apply to merge sort.  

    $ N=100000; src/random.awk $n | Debug/Sort -N $N -mMV 1
    arguments : -N 100000 -mMV 1
    qsort(3)      usec = 50627 call = 0     compare = 1536334 copy = 0
    merge_sort()  usec = 61082 call = 99999 compare = 1536334 copy = 1636333
    imerge_sort() usec = 56303 call = 99999 compare = 1536334 copy = 100007
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Index sorting of merge sort.  
Index sorting reduce copies near N.  

Apply to array_sort() of QM sort.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2maV 1
    arguments : -N 100000 -2maV 1
    qsort(3)     usec = 50867 call = 0      compare = 1535819 copy = 0
    qsort_log2() usec = 56090 call = 62210  compare = 1678278 copy = 911881
    merge_sort() usec = 59551 call = 99999  compare = 1535819 copy = 1635818
    array_sort() usec = 49534 call = 100071 compare = 1573409 copy = 400283
Copies are reduced to 1/4.

The following chart is accurate elapsed time with qsort(3) in various element size and N.
X axis is log(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) in 16 bytes/element and N=2^20(=1Mega) is 1.  
A chart shows the **ratio** and isn't the difference in each N.  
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
It is mentioned later about this.  

Merge sort in array_sort() can be replaced to index sorting with `-A m -P m` option,
and `-X m` option for pointer_sort().   

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mGaQV 1 -A m -X m -P m
    arguments : -N 100000 -2mGaQV 1 -A m -X m -P m
    qsort(3)         usec = 52814 call = 0      compare = 1536102 copy = 0
    qsort_log2()     usec = 57683 call = 62246  compare = 1677674 copy = 911870
    merge_sort()     usec = 59912 call = 99999  compare = 1536102 copy = 1636101
    merge_pointer(*) usec = 53885 call = 99999  compare = 1536102 copy = 100009
    array_sort()     usec = 53785 call = 100760 compare = 1569636 copy = 401572
    pointer_sort(*)  usec = 55306 call = 100760 compare = 1569636 copy = 100010
[merge_pointer(\*)](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
pointer sorting of 
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c)  
[pointer_sort(\*)](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
pointer sorting of 
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c)  
Copies of array_sort() are reduced than qsort_log2().
Copies of merge_pointer() and pointer_sort() are reduced to nearly N.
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