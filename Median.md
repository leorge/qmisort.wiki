[**rewriting now**]  
A simple solution against the malicious data is to choose the **median** of several elements.

    $ N=100; src/hole_middle.pl $N | Debug/Sort -N $N -R 1000000 -rP $N -D 3 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -10 | xargs echo
    4282 4283 4289 4290 4379 4568 4853 4950 4950 4950
    $ N=100; src/hole_middle.pl $N | Debug/Sort -N $N -R 1000000 -rP 8,$N -D 3 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -10 | xargs echo
    732 732 733 734 734 734 734 734 734 734
> -R 1000000 : Repeat a test N^3 times.
-D 3 : limit the randomization in the depth of recursion to 3.
-r : call quick_random()

The difference of commands above is -P option.
The 1st value of -P option is a threshold to choose the middle element as a pivot,
and the 2nd value is a threshold to choose the median of 3 elements.
Thus the 1st command entirely choose a random or middle element,
and the 2nd command choose the median of 3 elements until N <= 8.
Until the depth of recursion <= 3,
the 1st element is chosen in the first N/3 elements at random,
and distances between elements are N/3.
When the depth exceeds 3,
the 1st element is chosen at N/6 elements because of the middle of 1st N/3 elements.

The following tables exhibits rates of division in partitioning for a **single** random element.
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

The following table is the case of **median of 3** elements.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC 3 -l 1 -D 3 -V 2 |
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

The following table is the case of **median of odd(log2(N))** elements
where `odd(x) = (x - 1) | 1`.
If x is an even number then x is decreased one,
else if x is an odd number then x is not changed.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC l -l 1 -D 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1386                                              404
    01   573            162       290       168            257
    02   284  30   82   147  102  147  111  63   185  18   119
    03   26   53   67   99   110  126  96   65   77   29   
    04   11   25   42   68   60   57   79   58   42   21   2
    05        8    17   23   50   48   36   33   18   4    
    06        5    8    18   24   17   17   12   14   3    
    07        1    1    14   12   10   18   8    5    1    
    08                  4    3    11   7    4    1         
    09             1    1    3    4    3    1              
    10             1         4         2    1    1         
    11                            1    1         1         
    12                                      2              
    13                       1                             
> -C l : choose the median of odd(log2(N)) elements as a pivot.
The first element is chosen in the first N/k elements at random,
and distances between elements are also N/k.

The shape of distribution becomes sharper like an arrow head.
Thus, the median of odd(log2(N)) is more efficient than median of 3.  
log2(N) makes adequate number to pick up;
when N=2M, 21 elements are not too many,
when N=31, 3 elements are not too few.  

An array of
[pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))s
is used to search the median of more than 3 elements.
Partial array is sorted including the middle pointer.  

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
However, this operation is expensive.
On the contrary,
the median of 3 uses 3 pointers and compares with ternary operator,
thus median of 3 uses 3 is not expensive.
Therefore a hybrid choice is effective.
**-C h** option chooses the median of 3 elements if N\<32 (=2^5),
and chooses the median of log2(N) elements if N>=32.
However, the median of 3 is also a bit more expensive than a middle element,
thus the quick_random() chooses a middle element when N is small despite of -C option.
The cut-off number is defined by **-l** option,
and the default value is 8.

    $ N=10000; src/random.awk $N |
    > Debug/Sort -N $N -rC h -l 8 -V 2 | tee tmp$$ | tail -1
    quick_random() usec = 48243 call = 6244 compare = 132296 copy = 75091
    $ grep "pivot is at middle" tmp$$ | wc
       4504   27024  126112
    $ grep "random 3 : distance =" tmp$$ | wc
       1252   13772   66394
    $ grep "pivot_array(base, nmemb = " tmp$$ | wc
        488    6832   41167
> grep : linux command to print lines matching a pattern  

The middle element is chosen 4505 times,
the median of 3 random elements is chosen 1252 times,
and the median of random odd(log2(N)) elements is chosen 488 times.
4504+1252+488=6244:
I guess this portion adequate.

**-C v -V k** option is also available to choose a median of various elements with an array of pointers.
The default value of k is 5,
and k is reduced to a odd number.

The following chart exhibits relative performance in various -C options.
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
[Next] : [Secure quicksort](https://github.com/leorge/qmisort/wiki/Secure-quicksort)  