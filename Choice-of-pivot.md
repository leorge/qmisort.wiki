qsort_random() is slower than qsort_hole().
However, choice of pivot from several elements make it faster.  
[**qsort_random3()**](https://github.com/leorge/qmisort/blob/master/qsort_random3.c)
chooses median of random 3 elements as a pivot.
First element is selected randomly: random * N/3.
Displacement of other elements are +N/3, +2N/3 to the first element.
A random number [0,1) is gotten once at the beginning of the function.
If N < 8, pivot is the middle element.
8 is a default number, that can be changed by **-B** option in a command line.  
[**qsort_log2()**](https://github.com/leorge/qmisort/blob/master/qsort_log2.c)
chooses median of random odd(log2(N)) elements as a pivot.
odd(x) reduces x to odd number: odd(x) = (x - 1) bit_or 1.
First element is selected randomly: random * N/odd(log2(N)).
Displacement of other elements are +i*N/odd(log2(N)) (i = 1, 2, ...) to the first element.
An array of pointers of them are built and sorted.
Then, a middle pointer is chosen as a pivot.
If N < 8, pivot is the middle element like qsort_random3().

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -hrw2V 1 -B 300
    arguments : -N 10000 -hrw2V 1 -B 300
    qsort(3)        usec = 3928 call = 0    compare = 120514 copy = 0
    qsort_hole()    usec = 3537 call = 6956 compare = 157240 copy = 64771
    qsort_random()  usec = 3812 call = 6299 compare = 158185 copy = 72054
    qsort_random3() usec = 3830 call = 6293 compare = 142174 copy = 73190
    qsort_log2()    usec = 3862 call = 6295 compare = 138786 copy = 73662
The following chart exhibits accurate processing time.  
![Holes16](https://github.com/leorge/qmisort/wiki/images/holes16.png)  
qsort_hole() and qsort_random() is in a slower group,
qsort_random3() and qsort_log2() is in a faster group.  
The value of -B option to change choice of pivot is decided by the following chart.
X axis is log2(B), where B is value of -B option.  
![Bopt24](https://github.com/leorge/qmisort/wiki/images/Bopt24.png)  
![Bopt21](https://github.com/leorge/qmisort/wiki/images/Bopt21.png)  
![Bopt18](https://github.com/leorge/qmisort/wiki/images/Bopt18.png)  
Bottom of the curve of qsort_log2() is about 2^8.
The range from 200 to 500 may be appropriate.
However, any more argument is unnecessary,
because there are other better ways.


The following table is number of elements passed to recursive calls.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -f3V 2 | src/nmemb.awk
    log2(10000)=13 1    2    3    4   5   6   7  8  9  10 11 12 13 sum
    qsort_first()  2577 1714 1005 517 318 148 66 43 15 12 6  4  1  6426
    qsort_med3()   2657 1777 902  471 258 121 72 33 16 8  5  1  1  6322
Calls in qsort_med3() is less than that of qsort_first() if N >= 2^3.
qsort_med3() choose a pivot in median of 3 if N >= 8 = 2^3.  

The following table is rate of division in partitioning.
Rate is `left / (left + right)` in number of elements.
Range of 0.5 is [0.45, 0.55).  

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
qsort_first() appears flat.
qsort_med3() gatheres to the center.  
Therefore, qsort_med3() is more efficient than qsort_first().

I suggest to choose a median of about log2(N) elements as a pivot.
Actual formula is **`m = (log2(N) - 1) | 1`**.
If integer part of log2(N) is even number, m is reduced to odd number.
First element is picked up in first N/m elements **at random**.
Distance between elements is also N/m.  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -f32V 1
    arguments : -N 10000 -f32V 1
    qsort(3)      usec = 4124 call = 0    compare = 120482 copy = 0
    qsort_first() usec = 4528 call = 6422 compare = 163013 copy = 93273
    qsort_med3()  usec = 4436 call = 6358 compare = 149696 copy = 112788
    qsort_log2()  usec = 5266 call = 6237 compare = 132234 copy = 75371
[qsort_log2()](https://github.com/leorge/qmisort/blob/master/qsort_log2.c) :
Pivot is median of about log2(N) elements while N>=8.  
Comparisons in qsort_log2() to get a pivot is more than that of qsort_random.
Therefore, qsort_log2() is most efficient.  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -f32V 2 | src/nmemb.awk
    log2(10000)=13 1    2    3   4   5   6   7  8  9  10 11 12 13 sum
    qsort_first()  2549 1726 992 544 308 148 84 36 21 10 4  2  1  6425
    qsort_med3()   2743 1725 887 502 257 126 61 37 18 6  5  2  1  6370
    qsort_log2()   2450 1860 912 507 246 137 59 30 16 9  3  1  1  6231
qsort_log2() is most efficient while N >= 8(=2^3).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -32V 2 | src/rate.awk
    qsort_med3()
       0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00 637                                      1011
    01 358          233     502     228         402
    02 128  10  92  181 90  166 116 75  237 18  158
    03      29  42  108 141 127 116 88  80  39  2
    04 3    14  34  50  71  61  70  51  63  16  7
    05 1    12  24  37  39  32  35  29  20  14  1
    06      6   8   16  21  17  20  18  8   6
    07      4   10  7   11  9   9   9   7       1
    08      1   2   1   6   9   6   4   4       1
    09          1       2   4   5   1   1      
    10      1           3   2       2         
    11          2       1   1               1  
    12              1   1                     
    13                              1         
    
    qsort_log2()
       0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00 1378                                     345
    01 612          151     307     184         273
    02 340  24  91  151 97  125 83  66  166  11 135
    03 25   53  65  104 116 130 106 66  77   32 
    04 8    27  50  60  67  62  66  57  37   14 2
    05      9   23  37  42  46  54  24  12   3  
    06      5   7   16  23  30  14  10  8    6  
    07          1   8   18  9   11  8   2    1  
    08          3   3   7   9   4   6   4      
    09              3       5   2   1   1      
    10              2   3   1       1   1      
    11              1   1   2                 
    12                  1   1                 
    13                  1                     
Shape of qsort_log2() is very sharp like an arrow head.
Shape of qsort_med3() is not so sharp.
Therefore, Log2 choice is more efficient than median-of-3 while N is large.
However, any pivot choice decreases the efficiency in probability if N is small.  
I think that **hybrid** sorting is better than entire Quicksort.
A fixed number of elements is inappropriate to change algorithm from Quicksort to alternative.
Because the number becomes large with N.
2^7 elements appears appropriate above, appears too small below.  

    $ N=`echo 2^26 | bc`; src/random.awk $N | Debug/Sort -N $N -2V 2 | src/rate.awk
    qsort_log2()
       0.0     0.1    0.2    0.3     0.4    0.5    0.6    0.7    0.8     0.9    1
    00 9219970                                                                  2407148
    01 3926207               1049786        1993597              1087212        1813709
    02 2251626 150233 608733 1012304 577723 924956 587846 430063 1287575 149346 886946
    03 200928  376150 438160 765882  777687 774249 713782 462712 488690  209978 
    04 52365   189861 300048 412736  471109 443716 454540 345245 288505  129674 11654
    05 2096    41824  122363 219087  277986 297528 267856 191721 110853  27909  372
    06 1046    21556  64151  112778  144449 157004 142189 105573 61289   17656  509
    07 78      4636   23374  52876   78758  87869  78282  51628  22423   4112   41
    08 41      2431   12005  27037   39777  45023  39856  26809  12051   2213   31
    09 3       533    4336   12648   20930  24572  20741  12308  4210    557    5
    10 1       294    2199   6274    10510  12436  10653  6258   2085    271    3
    11         66     794    2848    5590   6610   5459   2859   787     62     
    12         27     413    1427    2749   3385   2738   1463   388     34     
    13         10     145    645     1473   1780   1377   678    141     7      
    14         4      77     304     692    938    729    336    75      4      
    15                31     157     335    473    342    176    15      2      
    16                14     76      172    228    186    73     11             
    17                4      41      81     124    100    37                    
    18                3      13      42     67     47     12     4              
    19                       12      25     23     26     12     1              
    20                       1       10     24     9      4                     
    21                       3       6      9      3      2                     
    22                1              3      5      2      1      1              
    23                               2      2      1                            
    24                       1              1             1                     
    25                               1      1                                   
Also, a fixed depth of recursive call is inappropriate to change algorithm.
Depth 7 appears appropriate above, appears too small below. 

    $ N=256; src/random.awk $N | Debug/Sort -N $N -2V 2 | src/rate.awk
    qsort_log2()
        0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  34                                      9
    01  13          2       9       3           12
    02  8       2   7       5   3   4   8       4
    03      1   1   3   1   5   3   1   1     
    04  1       2   3       3   2   1         
    05          1       1       2   1         
    06                          2   1   1     
    07                      1       1         
I guess that the depth of recursive call from 1/3 to 1/2 of log2(N)
is appropriate to change the algorithm.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  
[Next] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  