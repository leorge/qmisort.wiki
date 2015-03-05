Choice of pivot from several elements is better than picking up one element.  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -f3V 1
    arguments : -N 10000 -f3V 1
    qsort(3)      usec = 3820 call = 0    compare = 120449 copy = 0
    qsort_first() usec = 4256 call = 6451 compare = 154576 copy = 94908
    qsort_med3()  usec = 5312 call = 6343 compare = 152840 copy = 112875
qsort_first() compare to find a element to be swapped.
Additionally, qsort_med3() compare to choose a pivot.
Nevertheless, comparisons of qsort_med3() is less than qsort_first().
qsort_med3() is more efficient than qsort_first().  

The following is a distribution of number of element passed to recursive calls.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -f3V 2 | src/nmemb.awk
    log2(10000)=13 1    2    3    4   5   6   7  8  9  10 11 12 13 sum
    qsort_first()  2577 1714 1005 517 318 148 66 43 15 12 6  4  1  6426
    qsort_med3()   2657 1777 902  471 258 121 72 33 16 8  5  1  1  6322
Calls of qsort_med3() is less than that of qsort_first() if N >= 2^3.
qsort_med3() choose a pivot in median of 3 if N >= 8 = 2^3.
Thus, qsort_med3() is more efficient than qsort_first().  

The following is a distribution of rate of division in partitioning.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -f3V 2 | src/rate.awk 
    qsort_first()
        0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  449                                     1164
    01  295         180     451     209         471
    02  142 36  88  167 88  154 96  81  201 24  178
    03  55  73  70  94  92  69  88  72  79  109 67
    04  28  62  40  64  48  56  61  35  50  49  30
    05  10  18  36  28  27  28  29  22  32  22  16
    06  5   24  13  12  19  13  16  13  17  14  7
    07  4   8   7   6   12  7   7   9   7   6   2
    08      1   3   4   9   5   1   3   2   5   1
    09      4   1   2   1   1   2   3   2   4   1
    10          2       3       1   1   2      
    11      1           1       1           1  
    12                      1                  
    13          1                           1  
    
    qsort_med3()
        0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  696                                     1004
    01  341         213     478     236         441
    02  134 12  93  193 102 172 124 73  219 15  143
    03      24  47  113 110 124 111 84  90  30  2
    04  1   22  37  50  66  71  58  66  53  23  4
    05  1   13  30  25  34  37  40  33  19  16  1
    06      8   13  15  10  24  21  13  10  8   1
    07  1   5   11  11  12  12  8   5   4   3  
    08          5   2   7   1   7   3   3   1  
    09  1   1   2   1   3   3   4       2      
    10          2       2   1   3              
    11              1           1           1  
    12                          1   1   1      
    13                      1                  
Rate is left / (left + right) in number of elements.
Range of 0.5 is [0.45, 0.55).  
Distribution of qsort_first() is even.
However, distribution of qsort_med3() is a bit gathered to the center.  

I suggest to choose a median of about log2(N) elements as a pivot.
Specifically, formula is **`m = (log2(N) - 1) | 1`**.
If log2(N) is even number, log2(N) is reduced to odd number.  
First element is picked up from first floor(N/m) elements **at random**.
Distance between elements is also floor(N/m).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -fr2V 1
    arguments : -N 10000 -fr2V 1
    qsort(3)       usec = 4631 call = 0    compare = 120351 copy = 0
    qsort_first()  usec = 4646 call = 6448 compare = 157092 copy = 94452
    qsort_random() usec = 3679 call = 6269 compare = 158430 copy = 72282
    qsort_log2()   usec = 3690 call = 6252 compare = 131433 copy = 75253
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) :
Pivot is median of about log2(N) elements while N>=8.  

The following is a distribution of number of element passed to recursive calls.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -fr2V 2 | src/nmemb.awk
    log2(10000)=13 1    2    3    4   5   6   7  8  9  10 11 12 13 sum
    qsort_first()  2585 1697 999  551 289 162 69 41 23 10 8  2  2  6438
    qsort_random() 2382 1730 1027 565 307 147 78 32 21 11 6  3  1  6310
    qsort_log2()   2461 1896 913  510 235 128 64 29 17 6  5  1  1  6266
qsort_log2() is most efficient while N >= 8(=2^3).

The following is a distribution of rate of division in partitioning.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -fr2V 2 | src/rate.awk
    qsort_first()
        0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  427                                      1168
    01  268          171     429     211         510
    02  122  24  109 197 105 133 94  56  215 36  227
    03  53   90  59  75  83  81  101 76  87  88  81
    04  21   50  42  53  53  50  50  52  55  47  32
    05  12   17  24  27  34  36  24  28  21  26  20
    06  6    10  18  19  11  18  21  14  23  12  9
    07  2    6   5   4   6   9   12  7   7   7   1
    08  3    4   7       3   5   4   8   2   2   1
    09       1       1   6   1   2   2   1   2  
    10           1       1   2   1       2   1  
    11       1   1           1   1              
    12           2           1               1  
    13                                   1      
    
    qsort_random()
        0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  1376                                     366
    01  525          129     246     151         244
    02  307  41  101 132 87  142 87  66  154 26  108
    03  112  86  67  87  93  71  77  70  85  102 43
    04  35   50  46  49  53  40  49  41  72  47  24
    05  29   25  25  32  23  22  28  29  34  22  15
    06  11   15  10  21  10  12  22  18  11  12  9
    07  6    5   5   12  5   5   5   6   9   10  3
    08  1    8   4   6   6   1   4   3   3   3   3
    09  2    1   4   2   1       2   3   1   3  
    10       3   1       2   2   1       1   1  
    11  1                    1   1   1          
    12       1   1       1                      
    13  1                        1              
    
    qsort_log2()
        0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  1362                                     348
    01  559          163     303     182         271
    02  340  22  83  144 94  131 86  64  205 23  133
    03  28   52  53  109 115 101 114 64  71  26 
    04  9    37  38  60  53  63  75  69  56  20  1
    05       7   22  32  38  51  42  25  13  6  
    06       5   10  19  22  22  24  14  4   2   1
    07  1        4   3   14  21  10  8   1      
    08           1   1   7   6   7   3   2      
    09           1   1   4   4   1   6          
    10               2   3           1   1      
    11               1   2   1                  
    12               1       1                  
    13                   1                      
Shape of qsort_log2() is very sharp like an arrow head.
Shape of qsort_med3() is not so sharp.

Log2 selection is more effective than median-of-3 while N is big.
I guess that the depth of recursive call from 1/3 up to 1/2 of log2(N) is a good chance
to change to other algorithm before efficiency decreased.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Intentional data](https://github.com/leorge/qmisort/wiki/Intentional-data)  
[Next] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)