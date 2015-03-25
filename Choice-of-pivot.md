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
An array consisted of pointers of them are built and sorted.
Then, a middle pointer is chosen as a pivot.
If N < 8, pivot is the middle element like qsort_random3().

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -hrw2V 1 -B 300
    arguments : -N 10000 -hrw2V 1 -B 300
    qsort(3)        usec = 3928 call = 0    compare = 120514 copy = 0
    qsort_hole()    usec = 3537 call = 6956 compare = 157240 copy = 64771
    qsort_random()  usec = 3812 call = 6299 compare = 158185 copy = 72054
    qsort_random3() usec = 3830 call = 6293 compare = 142174 copy = 73190
    qsort_log2()    usec = 3862 call = 6295 compare = 138786 copy = 73662
Comparisons are qsort_hole() ~ qsort_random() > qsort_random3() > qsort_log2().  

The following chart exhibits accurate processing time in various N.
X axis is log2(N).
Y axis is normalized ***elapsed time* / *nlog(n)***,
where elapsed time of qsort(3) in N=2^20(=1Mega) is 1.  
![Holes16](https://github.com/leorge/qmisort/wiki/images/holes16.png)  
[Raw data is here](https://github.com/leorge/qmisort/wiki/text/holes16).  
qsort_hole() and qsort_random() is in a slower group,
qsort_random3() and qsort_log2() is in a faster group.  

The value of -B option is decided by the following charts.
X axis is log2(B), where B is value of -B option.
Y axis is normalized elapsed time where mean of qsort_hole() is 1.
![Bopt24](https://github.com/leorge/qmisort/wiki/images/Bopt24.png)  
![Bopt21](https://github.com/leorge/qmisort/wiki/images/Bopt21.png)  
![Bopt18](https://github.com/leorge/qmisort/wiki/images/Bopt18.png)  
[Raw data is here](https://github.com/leorge/qmisort/wiki/text/Boptions).  
Bottom of the curve of qsort_log2() are about 2^8.
The range from 200 to 500 may be appropriate.
However, no more argument is necessary,
because there is another better way.  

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
qsort_random3() gatheres to the center.
This is the reason why the comparisons of qsort_random() is 11% more than that of qsort_random3().
Complexity of comparison is *O*(*n^2*) if all of rate is 0 or 1,
and is *O*(*n*log(*n*)) if all of rate is 0.5.
Thus, qsort_random3() is more efficient than qsort_random().  
The shape of qsort_log2() is sharper than qsort_random3().
This is the reason why the comparisons of qsort_log() is a bit less than that of qsort_random3().
Whereas, qsort_log2() is a bit more complicated than qsort_random3().
This is the reason why processing time of them are not so different.  

However, qsort_random3() and qsort_log2() decreases the efficiency in probability if N is small.  
I think that a **hybrid** sorting is better than the entire Quicksort.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  
[Next] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  