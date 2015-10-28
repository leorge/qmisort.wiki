[**rewriting now**]  
rand(3) function is used to generate a random number on linux.
However it is
[about 10 times slower](https://github.com/leorge/CmpFunc/wiki)
than a fixed point operation.
Thus, it is expensive to choose a random pivot each time,
however it is excess.
I suggest to limit the randomization in 3 recursive depth,
then rand() is called up to 7 times: 1+2+4=7.
When the depth exceeds 3,
the random number should be reset to 0.5 for sorted data.

If the randomization is **once** and the generated random number is **reused**,
sorted data make the worst complexity in probability **1/N**.  
The following commands repeats a test N times
and output the largest 7 numbers of comparisons.

    $ src/sorted.awk 12 | xargs echo    # example
    00 01 02 03 04 05 06 07 08 09 10 11
    $ N=10000; src/sorted.awk $N |
    > Debug/Sort -N $N -R $N -rC r -ul 1 -D 1 -V 1 > depth1; head -5 depth1
    arguments : -N 10000 -R 10000 -rC r -ul 1 -D 1 -V 1
    qsort(3)       usec = 1524   call = 0    compare = 64608    copy = 0
    quick_random() usec = 2961   call = 5978 compare = 115645   copy = 23912
    quick_random() usec = 1157   call = 6833 compare = 146649   copy = 27332
    quick_random() usec = 3381   call = 7062 compare = 169128   copy = 28248
    $ # Get max. comparisons in the 10th field
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    20398911 20531443 21082578 23116890 29974418 34743762 49995000
> -R $N : Repeat the test N times  
-r C : pivot is a random element  
-u : reuse a random number in Debug build program.  
-l 1 : inhibit a choice of middle element.  
-D 1 : limits the rand() by the depth of recursive call of partitioning.
A random number is generated once.  
sort : linux command to sort lines of text files.
-n option compare according to string numerical value.  
tail : linux command to output the last part of files  
Awk script output the number of comparisons in quick_random()
at the 10th filed ($10) after the 2nd line (NR>2).
And the following commands output the largest 7 comparisons.  
[depth1](https://github.com/leorge/qmisort/wiki/text/depth1).  

The worst comparisons 49995000 (=N(N-1)/2) appears once as expected.
In the worst case,
generated random number **p** is p\<1/(2N) or p>=1-1/(2N) in range [0, 1),
then the first or last element is always chosen as a pivot.
And other number of comparisons are also large,
because if a random number **p** is not 0.5,
the first/last element is chosen when N becomes small.
For example, p\<0.001 then the first element is chosen when N\<500.
This is not a rare case.  
<!-- The depth of recursion doesn't solve it.
The following test exhibits the largest number of comparisons in 7 depth.

    $ N=10000; src/sorted.awk $N > sorted    # output 0000 to 9999
    $ for D in `seq 1 7`; do  # depth 1 up to 7
    > Debug/Sort -N $N -R $N -rC r -ul 1 -D $D -V 1 sorted | 
    > awk 'NR>2{print $10}' | sort -n | tail -1; done | xargs echo
    49995000 29809626 22821130 10796913 17806145 8415278 5382376
The convergence is slow.  -->
The simplest solution is to reset the random number to **0.5** instead of reuse.

    $ N=10000; src/sorted.awk $N |
    > Debug/Sort -N $N -R $N -rC r -l 1 -D 1 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    123604 123604 123617 123617 123617 123617 123617
> -u option is omitted to reset the random number to 0.5.

The largest number of comparisons 123617 is between the least and median of depth1 above.  

    $ awk 'NR>2{print $10}' depth1 | sort -n |
    > awk 'NR==1 || NR==5000' | xargs echo
    113631 141830
**The issue of sorted data is solved**.  

However, this solution raises another issue.
If the first random number is nearly 0.5 in probability 1/N,
the middle element is always chosen as a pivot.

    $ src/hole_middle.pl 12 | xargs echo   # sample of killer data
    00 02 04 06 08 10 11 03 07 01 09 05
    $ N=1000; src/hole_middle.pl $N > middle  # generate a killer data
    $ Debug/Sort -N $N -rC r -l 1 -D 0 -V 1 middle    # -D 0 inhibits rand()
    arguments : -N 1000 -rC r -l 1 -D 0 -V 1 middle
    qsort(3)       usec = 656  call = 0   compare = 6684   copy = 0
    quick_random() usec = 7030 call = 999 compare = 499500 copy = 2997
    $ Debug/Sort -N $N -R $N -rC r -l 1 -D 1 -V 1 middle |  # rand() is once
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    461692 461692 465484 465484 477201 477201 499500
> [hole_middle.pl](https://github.com/leorge/qmisort/blob/master/hole_middle.pl) :
perl scritp to generate a killer data.

When **-D 0** option inhibits randomization,
the number of comparisons is the worst: 499500=N(N-1)/2.
When a random number is generated once by **-D 1** option,
499500 appears once by the probability 1/N.  
While a single element is chosen as a pivot,
and the depth of recursion is **d**,
the probability of the worst case is **(1/N)^d** as below.

    $ N=100; src/hole_middle.pl $N > mid100
    $ Debug/Sort -N $N -rC r -l 1 -D 2 -V 1 -R 10000 mid100 |
    > awk 'NR>2{print $10}' | sort -n | tail | xargs echo
    3782 3922 3922 3922 3928 4076 4375 4853 4853 4950
    $ Debug/Sort -N $N -rC r -l 1 -D 3 -V 1 -R 1000000 mid100 |
    > awk 'NR>2{print $10}' | sort -n | tail | xargs echo
    4567 4568 4758 4758 4758 4853 4853 4853 4853 4950
The worst number of comparisons 4950 appears once as expected:
-D 2 option requires -R 10000,
and -D 3 option requires -R 1000000 when N=100.
Therefore, I guess the **depth 3** is necessary.

The malicious data generated by hole_middle.pl is a special data sequence.
Therefore, the choice of the **median of several elements** is a simple solution.

     $ N=100000; src/hole_middle.pl $N | Debug/Sort -N $N -rC 3 -D 3 -l 8 -V 1
    arguments : -N 100000 -rC 3 -D 3 -l 8 -V 1
    qsort(3)       usec = 34277 call = 0     compare = 1078487 copy = 0
    quick_random() usec = 46177 call = 66792 compare = 1645588 copy = 648631
> -C 3 : Choose the median of 3 random elements as a pivot.

The best pivot is the median of an array,
and the pivot divides an array into two equally,
however it is impossible to find it before sort.  
The following table exhibits rates of division in partitioning for a single random element.
The Rate is left/(left+right) in number of elements.
Range 0.5 is [0.45, 0.55).
Left index is log2(N).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC r -l 1 -D 3 -V 2 |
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

The following table choose median of 3 elements as a pivot.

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
> The first element is chosen in the first N/3 elements at random,
and distances between elements are N/3.

The distribution is gathered to the center.
Thus, the median of 3 elements is more efficient than a single element.

The following table choose median of odd(log2(N)) elements as a pivot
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
log2(N) is adequate number to pick up;
when N=2M, 21 elements are not too many,
when N=31, 3 elements are not too few.  

An index table is used to search the median of several elements.
The index table consists of pointer variables to array elements,
and partial array is sorted including the middle element.  

    (c, b, d, a, e)     sort pointers. pivot is the middle pointer d.
    (c, b, e, a, -) {d} save d, move e to the middle, hole is the last.
    (c, b, a, -, e) {d} move e (>d) to the last, move a (<d) to the 3rd.
    (c, b, a, d, e)     restore d then sorted.
    (c, b, a)           sort a partial array including the 3rd element.
                        pivot is the 2nd pointer b.
    (c, a, -)       {b} save b, move a to the 2nd, hole is the 3rd.
    (a, -, c)       {b} move c (>b) to the 3rd, move a (<b) to the first.
    (a, b, c)           restore b then sorted.
          (c)           sort a partial array (c) after b. done.
However, the operation with index table is expensive.
On the contrary,
the median of 3 uses 3 pointer variables and compares with ternary operator,
thus median of 3 uses 3 is not expensive.
Therefore a hybrid choice is also available.
**-C h** option chooses the median of 3 elements if N\<32 (=2^5),
and the median of log2(N) elements if N>=32.
However, the median of 3 is also expensive when N is more smaller,
thus the quick_random() choose a middle element as a pivot.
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
This is the number of calls following to "call = ".

**-C v -V k** option is also available to choose a median of odd(**k**) elements with index table.
The default value of k is 5.

The following chart exhibits relative performance in various -C options.
Y axis is normalized **elapsed time / Nlog2(N)**
where value of quick_hole at N=2^20 is 1.
X axis is log2(N).  
![pivot16](https://github.com/leorge/qmisort/wiki/images/pivot16.png)  
> The function name corresponds to the types of -C option.
quick_mix() is hybrid choice,
because quick_hybrid() is already exists.  
Data is [here](https://github.com/leorge/qmisort/wiki/text/pivot16).  

The median of 3 random elements is the fastest.
However, lines of quick_log2, quick_various and quick_mix are down slope,
and line of quick_random3 is up slope.
Thus quick_mix will be the fastest if N is huge.
A further investigation with huge main memory is required.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Malicious data](https://github.com/leorge/qmisort/wiki/Malicious-data)  
[Next] : [Secure quicksort](https://github.com/leorge/qmisort/wiki/Secure-quicksort)  