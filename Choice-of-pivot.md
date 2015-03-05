    log2(5000)=12 1    2   3   4   5   6  7  8  9  10 11 12 sum
    qsort_first() 1299 864 472 282 134 79 47 19 12 2  3  2  3215
    qsort_med3()  1355 872 449 260 124 65 34 16 8  5  2  1  3191
    log2(10000)=13 1    2    3    4   5   6   7  8  9  10 11 12 13 sum
    qsort_first()  2529 1672 1029 561 295 164 75 38 22 8  4  3  1  6401
    qsort_med3()   2642 1808 886  479 263 123 68 37 11 10 4  3  1  6335
    log2(100000)=16 1     2     3     4    5    6    7   8   9   10 11 12 13 14 15 16 sum
    qsort_first()   25816 16936 10085 5542 2880 1583 748 406 196 92 55 22 20 7  3  1  64392
    qsort_med3()    26851 17716 8930  4857 2531 1299 635 340 169 85 38 23 10 4  4  1  63493


I think that loss by bad pivot is xxxxxx while N is big.
I suggest to choose a median of log2(N) elements as a pivot.
First element is chosen from first floor(N/log2(N)) elements at random.
Distance between elements is floor(N/log2(N)).  

    qsort(3)        usec = 1402670  call = 0        compare = 41387363  copy = 0
    qsort_med3()    usec = 1710461  call = 2097151  compare = 61408370  copy = 34693495
    qsort_random()  usec = 1464750  call = 1318612  compare = 54622634  copy = 22644135
    qsort_log2()    usec = 1508720  call = 1307460  compare = 44744844  copy = 23676214
qsort(3) : GNU C lilbrary.  
[qsort_med3.c](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Conventional median-of-3 quicksort.  
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c) :
Random or middle pivot quicksort.  
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) :
Pivot is median of log2(N) elements while N>8.  

qsort_log2() is faster than qsort_med3(),
but slower than qsort_random() when N=2^21=2,097,152.  
The following qsort_log2() use log2(N) while N>2^14=16384,
that is 1/3 depth,
and choose middle element while N<=16384.

    qsort(3)        usec = 1428645  call = 0        compare = 41387363  copy = 0
    qsort_med3()    usec = 1752347  call = 2097151  compare = 61408370  copy = 34693495
    qsort_random()  usec = 1542463  call = 1318867  compare = 53925695  copy = 22707941
    qsort_log2()    usec = 1521434  call = 1308263  compare = 45011643  copy = 23647659
qsort_log2() is **not** slower than qsort_random().  
[Valley pattern](https://github.com/leorge/qmisort/blob/master/valley.awk)
(n-1, n-3, ..., 4, 2, 0, 1, 3, 5, ..., n-4, n-2 or  
n-1, n-3, ..., 5, 3, 1, 0, 2, 4, ..., n-4, n-2)
is a bad case for most pivot choice except qsort_log2().  

    qsort(3)        usec = 19440   call = 0      compare = 884463    copy = 0
    qsort_head()    usec = 117636  call = 99999  compare = 8120991   copy = 1214397
    qsort_middle()  usec = 676805  call = 99999  compare = 52928111  copy = 1036047
    qsort_med3()    usec = 101793  call = 99999  compare = 6476025   copy = 1337523
    qsort_hole()    usec = 100621  call = 66568  compare = 6747586   copy = 830234
    qsort_random()  usec = 674023  call = 57763  compare = 48860289  copy = 716111
    qsort_log2()    usec = 42580   call = 65041  compare = 1605144   copy = 942369
[qsort_head()](https://github.com/leorge/qmisort/blob/master/qsort_head.c) :
Pivot is a first element.  
[qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Pivot is a middle element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_tail.c) :
Pivot is a last element.  

The followings are histogram of left/(left+right) in elements.
Left index is log2(n).  

    qsort_med3() 0.0    0.1    0.2    0.3    0.4    0.5    0.6    0.7    0.8    0.9    1
    01                                251512        800991        101977
    02                  4509   25592  80603  81670  157212 55097  28407  46282  2881
    03                  9124   15549  31954  39900  47327  36472  21396  21327  6588
    04           469    5518   10726  14757  17034  19132  16864  13177  11423  5193   426
    05           431    3482   5573   7217   7943   8881   7849   6776   5788   3489   385
    06           382    1857   2746   3447   4079   4142   3956   3398   2792   1915   383
    07           244    968    1373   1741   1929   2050   1959   1721   1360   1009   254
    08           137    469    667    847    928    1048   1002   884    722    471    109
    09           79     223    352    424    499    475    489    414    332    247    65
    10           29     128    173    207    241    241    264    218    174    133    27
    11           15     60     90     115    115    114    116    102    90     58     20
    12           8      35     46     45     56     67     58     60     52     29     12
    13           4      20     34     34     25     27     24     22     18     17     8
    14                  4      11     12     11     11     24     14     11     10     2
    15                  6      9      7      9      5      4      11     6      3      2
    16                  1      1      2      6      5      3      4      1      6
    17                                3      3      1      2      1      1      1
    18                  1      4      1      1             1      1      1      2
    19                                                            1
    20                                                     1      1
    21                         1

    qsort_log2()   0.0    0.1    0.2    0.3    0.4    0.5    0.6    0.7    0.8    0.9    1
    00             286765                                                                75591
    01             123104               32606         62702         33750                56801
    02             70328  4407   19214  31855  17748  28929  18258  13555  40549  4694   27746
    03             4999   11879  13766  23648  24197  23947  22167  14317  15522  6600   
    04             1647   5886   9521   12714  14809  13926  14207  10883  8827   4109   323
    05             60     1326   3789   6750   8714   9354   8333   6144   3376   900    14
    06             27     654    1941   3390   4497   4918   4487   3321   1852   525    17
    07             1      177    719    1679   2540   2751   2381   1592   736    137    4
    08                    86     365    852    1251   1423   1220   879    353    61     1
    09                    23     148    401    628    777    676    353    147    14      
    10                    6      73     195    345    362    332    192    62     8       
    11                           22     89     185    209    163    109    30     2      1
    12                    2      10     35     97     105    87     31     15     1       
    13                           2      29     45     57     42     17     5              
    14                           3      9      17     36     15     11     5      1       
    15                           1      8      19     11     7      2      1               
    16                                  5      4      8      5
    17                                         3      4      6       2
    18                                         3      2
    19                                         2      1
    20                                                       2
Log2 selection is more effective than median-of-3 while N is big.
I guess 1/3 depth is a good chance to change to other algorithm
before efficiency decreased.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Intentional data](https://github.com/leorge/qmisort/wiki/Intentional-data)  
[Next] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)
