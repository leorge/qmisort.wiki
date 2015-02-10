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
Because amount of 2 sub-arrays at a final merge is same to the size of a final array.
Index sorting may be better if size of element is larger than sizeof(void\*).
It use 2 indexes,
and I named it **double index merge sort**.  
Procedure of
[index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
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
Comparisons of merge sort,
merge_sort() and imerge_sort(),
is sames to qsort(3)
and is **less 10 %** than qsort_log2().
However, copies of merge sort is larger than qsort_log2().
Because probability of copy to comparison is 0.5 in quicksort.
Copies of merge_sort() is comparisons + calls,
because when a sub array is empty,
remained sub array is copied.
Copies of imerge_sort() is nearly N.  

Accurate elapsed time in various element size and N is below.  
N is shown as log2(N).  

    size=16       12   13    14    15    16     17     18     19      20
    qsort         739  1593  3279  7335  15345  33090  71979  151389  319823
    qsort_log2    841  1671  3515  7582  16239  34722  74747  153543  324474
    merge_sort    780  1613  3394  7307  15742  33928  74972  152539  321968
    imerge_sort   771  1392  3005  6590  14540  31893  72318  166443  397242
    merge_pointer 598  1263  2736  5951  13292  28921  64663  141791  323564
    
    size=32       12   13    14    15    16     17     18     19      20
    qsort         831  1741  3960  8356  18495  38475  83066  177800  389099
    qsort_log2    761  1558  3338  7203  15188  32736  68773  145587  301155
    merge_sort    708  1468  3375  6934  15010  32278  70360  147655  323981
    imerge_sort   676  1415  3116  6801  15258  33746  77831  188768  445109
    merge_pointer 611  1280  2825  6168  13834  29908  68290  157329  362716
    
    size=64       12   13    14    15    16     17     18     19      20
    qsort         741  1607  3444  7865  17112  38506  99258  229382  523687
    qsort_log2    802  1731  3780  7682  17112  35379  75551  155722  337973
    merge_sort    788  1741  3862  8135  17908  39497  85300  179950  384977
    imerge_sort   671  1520  3358  7248  16420  36646  91248  218043  500979
    merge_pointer 605  1383  3035  6541  14739  32188  77991  179455  410951
    
    size=128      12   13    14    15    16     17     18     19      20
    qsort         784  1652  3827  8586  18942  49564  118779 270520  599155
    qsort_log2    826  1775  3918  8359  18282  42674  92143  205201  437784
    merge_sort    873  1933  4532  10100 23654  52940  113794 247950  622791
    imerge_sort   724  1554  3596  7745  17878  44471  104990 240402  545187
    merge_pointer 651  1390  3207  6801  15085  35795  85475  196744  444477
    
    size=256      12   13    14    15    16     17     18     19      20
    qsort         876  2041  4491  10411 27111  64979  148472 329034  726855
    qsort_log2    992  2402  4809  11291 26250  60501  134044 296670  649550
    merge_sort    1353 3183  7373  18725 45333  94638  207273 457157  1131320
    imerge_sort   820  1874  4128  9735  23948  56143  127353 285383  625038
    merge_pointer 708  1548  3456  7634  17963  42332  96432  220968  492870
    
    size=512      12   13    14    15    16     17     18     19      20
    qsort         1058 2375  5751  14653 34192  78188  172853 376539  820675
    qsort_log2    1402 3203  7697  18974 44702  101052 227252 507748  1122718
    merge_sort    2521 6236  17722 41386 92080  204627 453157 993162  2289838
    imerge_sort   972  2148  5453  13659 32523  74188  164408 360822  789581
    merge_pointer 730  1590  3620  8737  20302  46914  106587 240700  533573
    
    size=1024     12   13    14    15    16     17     18     19      20
    qsort         1361 3496  8762  20288 45070  100310 216203 464626  995103
    qsort_log2    2290 5713  13782 32833 76666  174489 378913 833095  1800431
    merge_sort    5561 16057 38846 85184 190750 424038 931193 2010080 4527329
    imerge_sort   1248 3176  8080  18498 42493  95297  208349 447426  970149
    merge_pointer 774  1753  4352  10264 23742  54033  122284 273701  600268
merge_pointer is a part of pointer sorting in imerge_sort().  
The following graph is in the case of 64 bytes/element.  
![merge64](https://cloud.githubusercontent.com/assets/9203919/6094149/59e2453c-af61-11e4-8a10-b92d87994384.png)  
X axis is log(n).
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort(3) in N=2^20(=1Mega) is 1.  
When N > 2^17 index sorting(qsort, imerge_sort and merge_pointer) has a positive slope.
I guess,
my PC have 9MiB cache memory and sizeof(void \*)=8
then log2(9\*1024\*1024/(64+8))=17,
therefore all of data can stay in cache memory while N <= 2^17,
and when N > 2^17 memory stall would be encountered.  
The following graph is a result of my another PC with 6MiB cache.
![image](https://github.com/leorge/qmisort/wiki/images/Cache6MiB.png)  
log2(6\*1024\*1024/72)=16.4.
Therefore, when N > 2^16 index sorting has a steep slope.  
In these graphs, merge_sort() seems better.
However, merge_sort() require require another array as a work space.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)