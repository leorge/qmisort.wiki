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
The following chart exhibits accurate processing time in various N.  
![Holes16](https://github.com/leorge/qmisort/wiki/images/holes16.png)  
qsort_hole() and qsort_random() is in a slower group,
qsort_random3() and qsort_log2() is in a faster group.  
The value of -B option to change choice of pivot is decided by the following chart.
X axis is log2(B), where B is value of -B option.  
![Bopt24](https://github.com/leorge/qmisort/wiki/images/Bopt24.png)  
![Bopt21](https://github.com/leorge/qmisort/wiki/images/Bopt21.png)  
![Bopt18](https://github.com/leorge/qmisort/wiki/images/Bopt18.png)  
[Data is here](https://github.com/leorge/qmisort/wiki/text/Boptions).  
Bottom of the curve of qsort_log2() are about 2^8.
The range from 200 to 500 may be appropriate.
However, no more argument is necessary,
because there are other better ways.  

The following table is rate of division in partitioning.
Rate is `left / (left + right)` in number of elements.
The range of 0.5 is [0.45, 0.55).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rw2V 2 | src/rate.awk 
    qsort_random()
        0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  1315                                     347
    01  550          143     263     128         238
    02  334  23  79  142 70  120 93  67  207 21  134
    03  123  84  66  81  70  80  59  71  98  95  53
    04  59   52  49  61  53  41  51  52  57  50  30
    05  16   18  25  27  31  31  31  17  28  23  13
    06  14   15  24  19  15  13  16  11  9   15  3
    07  9    10  14  3   5   8   4   8   10  8   3
    08       4   3   3   3   6   2   4   6   4   2
    09  2    4   1   2   1   2   2   2   1   5   1
    10           4   1   1           1       1  
    11       1       2   1           1           1
    12                   1                   1  
    13       1                           1      
    
    qsort_random3()
        0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  1394                                     352
    01  573          150     295     145         300
    02  297  30  103 162 91  134 96  57  191 17  111
    03  29   52  62  112 122 107 97  74  77  37 
    04  6    16  45  60  66  66  62  57  46  24  1
    05  2    10  25  24  40  34  40  20  30  6  
    06       8   11  21  17  18  16  14  14  5  
    07       2   4   7   12  9   13  3   11  2   1
    08       1   10  2   4   6   5   4   3   4  
    09       1       1   1   5   2   1   1   2  
    10           1       2   1   1   1   2   1  
    11               1   2   1   1           1  
    12                           1              
    13                   1                      
    
    qsort_log2()
        0.0  0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  1374                                     377
    01  563          144     300     162         295
    02  360  14  93  152 83  154 76  54  166 29  110
    03  22   60  71  130 121 108 98  62  74  31 
    04  6    31  40  66  71  53  71  49  50  17 
    05       8   14  29  40  36  55  31  18  2   1
    06       3   7   21  26  20  13  19  9   4  
    07           2   12  6   19  9   9   6      
    08       2   3   5   4   7   6   4   1      
    09               3   1   1   6   4          
    10                   4   1   1   1          
    11                   2   1   1              
    12               2                          
    13                               1          
qsort_random() appears flat.
qsort_log2() and qsort_random3() gatheres to the center.

qsort_log2() is more complicated and a bit sharper than qsort_random3().  
However, pivot choice in qsort_random3() and qsort_log2()
decreases the efficiency in probability if N is small.  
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