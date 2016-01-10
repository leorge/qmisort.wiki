[**Editing now**]  
The median of several elements as a pivot is more efficient than a single pivoting.  
The following table exhibits the rates of division in partitioning with **single** random pivoting.
Where the rate is left/(left+right) in number of elements,
range 0.5 is [0.45, 0.55),
and left index is log2(N).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rP $N -D 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1345                                              331
    01   556            134       287       130            270
    02   281  40   89   153  92   121  83   67   178  25   117
    03   111  75   65   89   93   75   81   55   91   77   50
    04   41   48   40   46   50   57   55   40   58   48   30
    05   21   25   30   26   28   26   31   28   33   28   14
    06   9    15   15   14   16   13   11   18   16   19   10
    07   1    4    10   7    8    7    9    4    7    8    1
    08   4    5    9    3    4    3    2    4    4         3
    09   2    2    2    2         2    2    5    2    1    1
    10        1    2    1    1              1    1    1    
    11        2    1    1                   1    1         
    12   1                             1              1    
    13                       1                             
> rate.awk : awk script to make a table above from the debugging information level 2.  
expand : linux command to convert tabs to spaces.

The distribution is almost flat.  
The following table is the case of **median of 3** elements while N\>8.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rP 8,$N -D 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1083                                              517
    01   249            229       594       215            
    02   129  26   107  195  134  189  136  77   141  9    
    03   20   55   58   113  112  105  94   80   56   35   
    04   8    34   41   68   72   59   66   51   44   10   1
    05   1    18   28   40   39   34   35   25   24   7    1
    06   2    5    5    24   24   19   14   12   14   5    
    07        2    6    9    8    9    11   8    7    1    
    08   2    2    2    4    2    4    5    2    3    1    
    09        2         1    3         5    5    5    1    1
    10             1         1    3              1         
    11                  1    1    1              1         
    12                  1                   1              
    13                  1                                  
The distribution is gathered to the center,
thus the median of 3 elements is more efficient than a single pivoting.

Median of 3 elements uses 3
[pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))s.
In this project, the 1st pointer refers an element in the range [N/8, 3N/8),
and the distance between elements is N/4,
thus other pointer refers elements in the range [3N/8, 5N/8), [5N/8, 7N/8).  
Median of 5 elements uses 5 pointers.
In this project, the 1st pointer refers an element in the range [0, 3N/16),
and the distance between other pointers is 3N/16,
thus other pointers refers elements in the range [3N/16, 6N/16),
[6N/16, 9N/16), [9N/16, 12N/16) and [12N/16, 15N/16).  
Median of log2 is also available,
defined as median of odd((int)log2(N)-1) elements,
where `odd(X) = x | 1` to make an odd number,
thus an even number is decreased 1,
and an odd number is not changed.
Note that **(int)log2(N)** returns the bit width of N.
For example, from 128 up to 255 returns 7.

To get median of log2, the array is reordered partially including the middle pointer as below.

    (c, b, d, a, e)     picked up pointers. pivot is the middle pointer d.
    (c, b, e, a, -) {d} save d, move e to the middle, hole is the last.
    (c, b, a, -, e) {d} move e (>d) to the last, move a (<d) to the 3rd.
    (c, b, a, d, e)     restore d.
    (c, b, a), d, (e)   divide to sub-partitions.
    (c, b, a)           ignore d and (e). pivot is the 2nd pointer b.
    (c, a, -)       {b} save b, move a to the 2nd, hole is the 3rd.
    (a, -, c)       {b} move c (>b) to the 3rd, move a (<b) to the first.
    (a, b, c)           restore b.
    (a), b, (c)         divide to sub-partitions.
            (c)         (c) is the middle element. done.
However, this operation is more expensive than median of 5.

The following chart exhibits relative processing time in various **k**,
where k is a threshold number to change from the median of several elements to the middle element for pivoting.
Y axis is normalized **elapsed time / *n*log(*n*)**
where the average of quick_hole is 1.  
![middle](https://github.com/leorge/qmisort/wiki/images/middle.png)  
> median3 : change median of 3 to middle.  
median5 : change median of 5 to middle.  
medlog2 : change median of log2 to middle.  
[Data](https://github.com/leorge/qmisort/wiki/text/middle).  

At the right end, the middle element is chosen as a pivot in every median lines,
thus the efficiency decreases.
At the left end of the lines, the median of several elements is chosen as a pivot,
thus the most expensive medlog2() is the slowest,
and the most inexpensive median3() is the fastest.
The bottom of line is the best **k**,
and they appears as below.

    median3() : 2^5
    median5() : 2^6 ~ 2^8
    medlog2() : 2^9
Therefore, the combination of them is available.
However, the median of log2 has a small problem.
When N=2^9=512 then odd((int)log2(N) - 1) = 9.
There is unexpected gap from 5.
Thus I redefined the median of log2 to odd((int)(log2(N)/2))=**odd((int)log2(sqrt(N)))**
where sqrt() is a square root function.
then odd(log2(512)/2)=5.
If N is in the range [256, 4096),
odd(log2(N)/2) = 5,
thus median of 5 can be used in the range instead of median of log2.  
I determined the ranges of combined medians as below.

         N       pivoting
    -----------  --------------
       2 ~ 31    middle
      32 ~ 127   median of 3
     128 ~ 4095  median of 5
    4096 ~       median of log2
The following chart exhibits relative processing time in various medians for random data sequence.
Y axis is normalized **elapsed time / *n*log(*n*)**
where value of quick_hole at N=2^20 is 1.  
![medians](https://github.com/leorge/qmisort/wiki/images/medians.png)  
> med35L : median of 3, 5 and log2.  
[Data](https://github.com/leorge/qmisort/wiki/text/medians).  

When N>2^20(=1Mega), the median of several elements are faster than the simplest quick_hole().
The median of 3 is slower than other medians,
and the combined medians is the fastest.

The following chart exhibits relative processing time of medians for valley data sequence.
Y axis is normalized **elapsed time / *n*log(*n*)**
where value of quick_hole() at N=2^20 is 1 for random data sequence.  
![valley](https://github.com/leorge/qmisort/wiki/images/valley.png)  
> [data](https://github.com/leorge/qmisort/wiki/text/valley)

median3() is behind median5(),
and they are faster than quick_hole() for random data sequence.
medlog2() is slower than them,
thus median of 5 elements is the best.

However, combination with other medians may be more efficient.
!!!!!!!!!!!!!!







The following chart exhibits relative performance in various medians for random data sequence.
Y axis is normalized **elapsed time / *n*log(*n*)**
where value of quick_hole at N=2^20 is 1.  
![medians](https://github.com/leorge/qmisort/wiki/images/medians.png)  
> middle : The middle element is chosen as a pivot.  
med3+5 : middle (N<32), median of 3 (N<256) else median of 5.  
med3+L : middle (N<32), median of 3 (N<1024) else median of log2.  
med5+L : middle (N<256), median of 5 (N<4096) else median of log2.  
med35L : middle (N<32), median of 3 (N<256), median of 5 (N<4096) else median of log2.  
**Function names are modified in the
[test script](https://github.com/leorge/qmisort/wiki/text/pivot)**,
and the data is stored at the bottom of the file.  

median3() is not so fast.
If N > 2^20,
med3+L(), med5+L() and med35L() are the fastest,
thus the median of log2 elements is efficient.

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Random choice](https://github.com/leorge/qmisort/wiki/Random-choice)  
[Next] : [Secure Quicksort](https://github.com/leorge/qmisort/wiki/Secure-Quicksort)  