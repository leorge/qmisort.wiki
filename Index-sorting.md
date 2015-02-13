[**Writing now**]  
[Index sorting](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  
Procedure of it is below.

1. make an index
1. sort index (pointer sorting)
1. reorder array with cyclic permutation

For example.  

    ( a,  c,  d,  b)    Initial array.
    [&a, &c, &d, &b]    Make a index.
    [&a, &b, &c, &d]    Sort the index.
    ( a,  c,  d,  b)    Pick up 1st index '&a' that points 1st element.
                        Do nothing.
    ( a,  -,  d,  b) c  Pick up 2nd index '&b' that point 4th element.
                        Remove 2nd element 'c' from array and save.
    ( a,  b,  d,  -) c  Move 4th element 'b' to 2nd position.
    ( a,  b,  -,  d) c  4th index '&d' point 3rd element,
                        move 3rd element 'd' to 4th position.
    ( a,  b,  c,  d)    3rd index '&c' points 2nd element.
                        That is a picked up position.
                        Restore saved 'b' to 2nd position.
    ( a,  b,  c,  d)    Pick up 3rd index '&c' that points 3rd element.
                        Do nothing.
    ( a,  b,  c,  d)    Pick up 4th index '&d' that points 4th element.
                        Do nothing.
Merge sort in a hybrid sorting can be index sorting with **-A m -P m** option.
array_sort() and merge_sort() can be index sorting.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mMaqV 1 -A m -X m -P m
    arguments : -N 100000 -2mMaqV 1 -A m -X m -P m
    qsort(3)      usec = 50099 call = 0      compare = 1536455 copy = 0
    qsort_log2()  usec = 54947 call = 62298  compare = 1686801 copy = 909883
    merge_sort()  usec = 61220 call = 99999  compare = 1536455 copy = 1636454
    imerge_sort() usec = 60963 call = 99999  compare = 1536455 copy = 100018
    array_sort()  usec = 51350 call = 100758 compare = 1575644 copy = 400034
    index_sort()  usec = 58813 call = 100758 compare = 1575644 copy = 100010
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
index sorting of merge_sort(). double index merge sort.  
[index_sort()](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
Index sorting of array_sort().  

Copies of array_sort() has been less than qsort_log2().
Copies of imerge_sort() and index_sort() are nearly N.
And array_sort() has become to be fastest.  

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
![merge64](https://github.com/leorge/qmisort/wiki/images/merge64.png)  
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
However, merge_sort() require another array as a work space.  

    $ src/evaluate.sh 010 20 -mMaq -A M -X M -P M | src/evaluate.awk
    size=16     12   13    14    15    16     17     18     19      20
    qsort       731  1589  3418  7396  15657  33820  72010  150336  315968
    merge_sort  748  1555  3630  7479  15957  36210  69507  158379  315963
    imerge_sort 659  1428  3124  6743  14338  33212  69239  165424  383709
    array_sort  676  1436  3092  6570  13948  30442  62114  139926  279116
    index_sort  703  1489  3295  7123  14899  34552  71466  169402  395633
    
![hybrid64](https://cloud.githubusercontent.com/assets/9203919/6136796/21c82d12-b1b7-11e4-9544-40b8d715d128.png)  

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] :  [Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)