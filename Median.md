[**rewriting now**]  
Choice of the median of several elements as a pivot is more efficient than a choice of a single element.
The following tables exhibits rates of division in partitioning with **single** element.
The Rate is left/(left+right) in number of elements.
Range 0.5 is [0.45, 0.55).
Left index is log2(N).  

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

The rate is distributed equally.
Thus, a single random element is inefficient.  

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
The distribution is gathered to the center.
Thus, the median of 3 elements is more efficient than a single element.

Median of 3 use 3
[pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))s p1, p2, p3,
and distance between elements pointed by pointers is N/4.
p1 points an element in the range [N/8, 3N/8)
until the depth of recursion does not reach to 3.
Thus, other pointers points in the range [3N/8, 5N/8), [5N/8, 7N/8). 
and if the depth of recursion exceed 3,
pointers points elements at N/4, 2N/4, 3N/4.  
An important point is to locate one point around the center
not placing each point to the equal distance for sorted data.

For example, a function
[median_of_5()](https://github.com/leorge/qmisort/blob/master/get_pivot.c)
locate pointers in ranges
[0, N/4), [5N/16, 7N/16), [7N/16, 9N/16), [9N/16, 11N/16) and [3N/4, N).  
The following example does not use the random choice.

    $ src/sorted.awk 16 | Debug/Sort -rP 15,0,16 -D 0 -V 2 | grep Median
    Median of 5 in 16 from 02 06 08 10 14 --> 08


Median of 5 or median of log2(N) are also available.
Median of 3 or 5 pick up
and choose the position among them.
Median of log2(N) pick up odd(log2(N)) pointers and sort a partial array including the middle pointer.
Where `odd(X) = (x-1) | 1` to make an odd number.  
The following list exhibit the behavior of sort.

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
However, this operation may be expensive.










The following chart exhibits relative performance in various choice of median.
Y axis is normalized **elapsed time / *n*log(*n*)**
where value of quick_hole at N=2^20 is 1.  
![pivot](https://github.com/leorge/qmisort/wiki/images/pivot.png)  
> The function name corresponds to the types of -C option.
quick_mix() means hybrid choice,
because quick_hybrid() is already exists.  
Data is [here](https://github.com/leorge/qmisort/wiki/text/pivot).  

The median of 3 random elements is the fastest.
However, lines of quick_log2, quick_various and quick_mix are downward,
and line of quick_random3 is upward.
Thus quick_mix would be the fastest if N is huge.
A further investigation is required with huge main memory.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Random choice](https://github.com/leorge/qmisort/wiki/Random-choice)  
[Next] : [Secure Quicksort](https://github.com/leorge/qmisort/wiki/Secure-Quicksort)  
