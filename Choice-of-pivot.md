[**rewriting now**]  
rand(3) function is used to generate a random number on linux.
However it is
[about 10 times slower](https://github.com/leorge/CmpFunc/wiki)
than a fixed point operation.
Thus, it is expensive to choose a random pivot each time.
However it is excess.
I suggest to chose the median of 3 random elements as a pivot,
and to limit the randomization in the first 3 depth of recursive calls,
then rand() is called up to 7 times: 1+2+4=7.
When the depth exceeds 3,
the random number should be reset to 0.5 for sorted data.

If the randomization is **once** and the generated random number is **reused**,
sorted data make the worst complexity in probability **1/N**.
In the worst case,
generated random number **p** is p\<1/(2N) or p>=1-1/(2N) in range [0, 1),
then the first or last element is always chosen as a pivot.  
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
-u : reuse random number in Debug build program.  
-l 1 : inhibit hybrid sort.  
-D 1 : limits the rand() by the depth of recursive call of partitioning.
A random number is generated once.  
sort : linux command to sort lines of text files.
-n option compare according to string numerical value.  
tail : linux command to output the last part of files  
depth1 is [here](https://github.com/leorge/qmisort/wiki/text/depth1).  

Awk script output the number of comparisons in quick_random()
at the 10th filed ($10) after the 2nd line (NR>2).
And the following commands output the largest 7 comparisons.
The worst comparisons 49995000 (=N(N-1)/2) appears once as expected.
Other largest comparisons are large too,
because if a random number **p** is not 0.5,
the first/last element is chosen when N becomes small.
For example, p\<0.001 then the first element is chosen when N\<500.
This is not a rare case.  
The depth of recursion doesn't solve it.
The following test exhibits the largest comparisons in 7 depth.

    $ N=10000; src/sorted.awk $N > sorted    # output 0000 to 9999
    $ for D in `seq 1 7`; do  # depth 1 up to 7
    > Debug/Sort -N $N -R $N -rC r -ul 1 -D $D -V 1 sorted | 
    > awk 'NR>2{print $10}' | sort -n | tail -1; done | xargs echo
    49995000 29809626 22821130 10796913 17806145 8415278 5382376
The convergence is slow.  
The simplest solution is to reset the random number to **0.5**.

    $ N=10000; src/sorted.awk $N |
    > Debug/Sort -N $N -R $N -rC r -l 1 -D 1 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    123604 123604 123617 123617 123617 123617 123617
> -u option is omitted to reset the random number to 0.5.

The largest number of comparisons 123617 is between the least and median of depth1 above.  

    $ awk 'NR>2{print $10}' depth1 | sort -n |
    > awk 'NR==1 || NR==5000' | xargs echo
    113631 141830
The issue of sorted data is solved.  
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
    $ Debug/Sort -N $N -R $N -rC r -l 1 -D 1 -V 1 middle |  # -D 1 calls rand() once
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    461692 461692 465484 465484 477201 477201 499500
> [hole_middle.pl](https://github.com/leorge/qmisort/blob/master/hole_middle.pl) :
perl scritp to generate a killer data.

When **-D 0** option inhibits randomization,
the number of comparisons is the worst: 499500=N(N-1)/2.
When a random number is generated once by **-D 1** option,
the worst number of comparisons 499500 appears once by the probability 1/N.  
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
The worst case appears once as expected:
the number of comparisons in the worst case is 4950,
when N=100 and the depth is 2, the test is repeated 10,000 times,
and when the depth is 3, the test is repeated 1,000,000 times.
If N=1K then 1G times of try might be required to encounter the worst case.
Therefore, I think that the **depth 3 is secure**.




There is a need to examine the number of elements to choose a pivot:
median of 3, 5 or more.
quick_random() has 5 options to choose a pivot.
**-C r** option chooses a single element.
**-C 3** option chooses a median of 3 elements;
the first element is chosen in the first N/3 elements at random,
and distances between elements are N/3.
Three pointers p1, p2, p3 hold pointer to them,
and they are compared as below.

    pivot = (comp(p1, p3) < 0 ?
            (comp(p2, p1) < 0 ? p1: (comp(p2, p3) < 0 ? p2 : p3)) :
            (comp(p2, p3) < 0 ? p3: (comp(p2, p1) < 0 ? p2 : p1)));
The median of 3 is expensive when N is small,
thus test program choose a middle element as a pivot.
The threshold can be defined by **-l** option,
and the default value is 8.

The following table exhibits rates of division in partitioning.
The Rate is `left/(left+right)` in the number of elements.
Range of 0.5 is [0.45, 0.55).
Left index is log2(N).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1341                                              380
    01   590            161       286       189            280
    02   358  31   93   133  83   142  93   48   173  21   120
    03   28   59   60   113  110  118  100  70   64   39   
    04   11   27   40   54   71   58   77   59   39   18   1
    05   3    12   23   26   42   31   28   26   32   12   2
    06        5    11   15   12   22   22   25   16   13   2
    07        3    7    6    8    14   8    8    9    4    1
    08        2    2    4    5    4    7    2    2    1    1
    09        1    2    2    3    5    2    2    1         
    10                            3    1    1         1    
    11                            1         2    2         
    12             1                                       
    13        1                   1                        
> rate.awk : awk script to make a table above from the debugging information level 2.  
expand : linux command to convert tabs to spaces.

The distribution is gathered to the center.
However, it appears inefficient.
Therefore, the test program can choose among more elements for a pivot.
**-C v** option chooses a median of k elements with index table.
The default value of k is 5.
k is modified by `(k-1) OR 1` to be odd number.
The first element is chosen in the first N/k elements at random,
and distances between element are also N/k.
The index table holds k pointers,
and partial array is sorted in the side that includes the middle element.  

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
**-C l** option chooses a median of about log2(n) elements as above;
log2(n) is also modified to be odd number.
When n=2M, median of 21 elements is not too large.
When n=31, median of 3 elements is not too small.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC l -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1360                                              352
    01   584            143       304       148            270
    02   329  18   86   144  84   138  85   62   202  33   143
    03   24   51   69   127  108  120  103  64   69   44   
    04   11   26   37   55   72   68   67   55   46   11   
    05   1    6    22   29   43   46   30   38   21   4    
    06        3    9    16   26   21   18   15   15   3    
    07             3    6    17   12   12   7    1    2    
    08             1    4    12   3    3    6    1         
    09                  2    1    4    4    4              
    10             1    1         1    3         1    1    
    11                  1              2    1              
    12                  1    1                             
    13                            1                          
The distribution becomes sharp.
However, the operation with index table is expensive,
thus a hybrid choice is better.
**-C h** option chooses the median of 3 elements if N\<32 (=2^5),
and the median of log2(N) elements if N>=32.

    $ N=10000; src/random.awk $N |
    > Debug/Sort -N $N -rC h -V 2 | tee tmp$$ | tail -1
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
and the median of random log2(N) elements is chosen 488 times.
4504+1252+488=6244.
I think that it is good balance.

The following chart exhibits the difference of performance in various -C options.
X axis is log2(N).
Y axis is normalized **elapsed time / Nlog2(N)**
where value of quick_hole at N=2^20 is 1.  
![pivot16](https://github.com/leorge/qmisort/wiki/images/pivot16.png)  
> Data is [here](https://github.com/leorge/qmisort/wiki/text/pivot16).  

The function name is corresponded to -C option.
The median of 3 random elements is the fastest.
The median of log2(N) random elements is worse than I expected.






The following test examines quick_random() for various data sequences.

    $ N=100000; for s in n111.awk n11n.awk n1n1.awk n1nn.awk nn11.awk nn1n.awk \
    > nnn1.awk nnnn.awk random.awk sorted.awk reverse.awk median3.awk middle.pl \
    > hole_middle.pl valley.awk; do src/$s $N |
    > Debug/Sort -N $N -rC r -l 1 -D 10 -V 1 | tail -1 |
    > awk -v s=$s 'BEGIN{OFS="\t"}{$1=s;print}' ; done
    n111.awk       usec = 1628   call = 1     compare = 99999   copy = 4
    n11n.awk       usec = 4865   call = 17    compare = 325113  copy = 68
    n1n1.awk       usec = 3356   call = 3     compare = 199996  copy = 50012
    n1nn.awk       usec = 3748   call = 2     compare = 199996  copy = 9
    nn11.awk       usec = 5367   call = 4     compare = 299993  copy = 100013
    nn1n.awk       usec = 1271   call = 2     compare = 100000  copy = 10
    nnn1.awk       usec = 2544   call = 2     compare = 177345  copy = 10
    nnnn.awk       usec = 1339   call = 1     compare = 99999   copy = 4
    random.awk     usec = 57099  call = 62845 compare = 2086929 copy = 868052
    sorted.awk     usec = 32076  call = 59123 compare = 1770365 copy = 218296
    reverse.awk    usec = 35515  call = 65052 compare = 1742474 copy = 340900
    median3.awk    usec = 36407  call = 71538 compare = 1781506 copy = 263107
    middle.pl      usec = 54430  call = 66191 compare = 2695916 copy = 611710
    hole_middle.pl usec = 49177  call = 65324 compare = 2308003 copy = 606782
    valley.awk     usec = 100456 call = 60088 compare = 5629116 copy = 803424




The following chart exhibits the performance of various type of quicksort.
X axis is log2(N).
Y axis is normalized **elapsed time / Nlog2(N)**
where value of quick_hole at N=2^20 is 1.  
![qsort16](https://github.com/leorge/qmisort/wiki/images/qsort16.png)  
> Data is [here](https://github.com/leorge/qmisort/wiki/text/qsort16).  

qsort is GNU library.
qsort_first, qsort_middle, qsort_med3 are conventional quicksort using swaps and slower than qsort.
quick_hole and quick_random are using a hole and faster than qsort.
quick_hole, is the fastest because of simpleness, but unguarded.
quick_random is the second fastest, and **secure**.  

Key points of the new quicksort are below.  

1. Use of a hole instead of swaps to reduce copies.
1. Asymmetric loop and excluding continuous equal elements from partitioning for repeated data.
1. If N>=9(=3\*3) a pivot is the median of random 3 elements
to prevent from quadratic time complexity for intentional data.
1. A pivot is the middle element if N<9.
1. Randomization is limited by the depth of recursion. Default depth is 3.
1. Reset the random numbers to 0.5 after the recursive calls reached to the limit.

Next step is the hybrid sort.
Thus, here is the goal of entire quicksort.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Random pivot](https://github.com/leorge/qmisort/wiki/Random-pivot)  
[Next] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  