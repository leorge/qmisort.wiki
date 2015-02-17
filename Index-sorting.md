[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  
Procedure of it is below.

1. make an index
1. sort index (pointer sorting)
1. reorder array with cyclic permutation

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
array_sort() is the fastest at a glance.  

The following charts are accurate elapsed time in various element size and N.
X axis is log(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) in 16 bytes/element and N=2^20(=1Mega) is 1.  

    $ src/evaluate.sh 4 26 -32mMaq -A m -X m -P m | src/evaluate.awk
    size=16     12  13   14   15   16    17    18    19     20     21     22      23      24       25       26
    qsort       728 1558 3394 7450 15691 33876 70851 153743 320588 691857 1427433 2956896 6150511  12861497 26658552
    qsort_med3  779 1612 3502 7534 16534 34306 72843 156128 327730 715709 1445334 3008828 6281689  13137265 27356868
    qsort_log2  783 1646 3520 7613 16601 34418 73362 153949 323614 695571 1418825 2955887 6148626  12836004 26723265
    merge_sort  738 1520 3367 7260 15548 32851 70922 149821 314385 676344 1378956 2863227 5981346  12429310 25975088
    imerge_sort 653 1378 3032 6631 14758 32027 70343 164877 395721 919880 2011242 4461011 9739896  21240523 46335820
    array_sort  663 1384 3013 6363 14363 29857 63291 134884 287396 603295 1275025 2671686 5615819  11788671 25010694
    index_sort  682 1443 3136 6785 15434 33342 72003 169168 410262 937861 2110290 4678694 10367750 22987776 50068047
![index16](https://github.com/leorge/qmisort/wiki/images/index16.png)  
A chart shows the **ratio** and isn't the difference in each N.  

    size=64     12  13   14   15   16    17    18    19     20     21      22      23      24
    qsort       726 1568 3434 7680 16629 38573 96091 227064 530560 1179336 2542647 5541010 12032157
    qsort_med3  790 1735 3693 7883 17022 35802 78380 164984 358009 761939  1564198 3359206 7056786
    qsort_log2  802 1687 3625 7779 16082 35259 73393 156939 348872 726788  1486566 3174178 6438155
    merge_sort  756 1644 3627 8017 17194 37853 81567 171277 367625 758630  1594244 3354734 7964592
    imerge_sort 665 1511 3315 7246 16042 36637 91529 214855 501344 1099996 2420708 5325445 11551344
    array_sort  673 1474 3157 6719 14410 31289 67010 145083 318011 653905  1385371 2968647 6205303
    index_sort  696 1563 3343 7479 16278 36996 90904 211600 490823 1067908 2405296 5329484 11578985
![index64](https://github.com/leorge/qmisort/wiki/images/index64.png)  

    size=256    12   13    14    15    16     17     18     19      20
    qsort       853  2024  4371  10396 26713  65433  148895 334953  725552
    qsort_med3  1137 2487  5568  12719 30208  65490  147814 322301  699027
    qsort_log2  997  2207  4851  11234 26087  59539  134097 297076  647008
    merge_sort  1283 3108  7576  18955 45371  94164  207797 455575  1128604
    imerge_sort 794  1846  4066  9790  24011  56107  127369 284964  627440
    array_sort  845  1882  4210  9794  23056  53164  122002 273940  602191
    index_sort  820  1876  4083  9793  24209  55628  127492 287178  627437
![index256](https://github.com/leorge/qmisort/wiki/images/index256.png)  

    size=1024   12   13    14    15    16     17     18     19      20
    qsort       1315 3426  8460  19900 44906  98246  212392 458058  978127
    qsort_med3  2677 6470  15197 35824 81039  184352 395532 874993  1896794
    qsort_log2  2284 5633  13684 32406 77353  167269 371597 826273  1815175
    merge_sort  5442 15848 38264 85570 189254 422964 924376 2019420 4415417
    imerge_sort 1215 3158  7891  18448 42063  93594  205202 439491  937590
    array_sort  1643 4256  10473 25760 62191  137602 307295 677902  1475158
    index_sort  1233 3182  7776  18294 41774  93685  204221 441068  937335
![index1024](https://github.com/leorge/qmisort/wiki/images/index1024.png)  
All of data in text :
[16](https://github.com/leorge/qmisort/wiki/text/index16)
, [64](https://github.com/leorge/qmisort/wiki/text/index64)
, [256 and 1024](https://github.com/leorge/qmisort/wiki/text/index1024)
bytes/element  
merge_sort() is impractical for large element.  
Index sorting(imerge_sort and index_sort) have a steep slope
when **N > 2^18** in **16** bytes/element,
and when **N > 2^17** in **64** bytes/element.
My PC has 9MiB cache memory and sizeof(void \*) is 8
then log2(9\*1024\*1024/(**16**+8))=**18.58**,
and log2(9\*1024\*1024/(**64**+8))=**17.00**.
Therefore, I guess when all of data can't stay in cache memory,
memory stall encountered.  
Array sorting (merge_sort, qsort_med3, qsort_log2 and array_sort)
have no steep slope,
because partition is reduced to be small enough for cache memory after several division.  
qsort(3) behave as an array sorting when 16 bytes/element,
as an index sorting when 64 bytes/element and more.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] :  [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)