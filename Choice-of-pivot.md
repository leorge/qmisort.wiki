There is a problem to be examined in choice of pivot:
How many elements to choose the median for a pivot.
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
**-C h** option chooses the median of 3 elements if N<32 (=2^5),
and the median of log2(N) elements if N>=32.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC h -V 2 > tmp$$
    $ src/nmemb.awk tmp$$
    log2(10000)=13 1    2    3   4   5   6   7  8  9  10 11 12 13 sum
    quick_random() 2410 1901 938 507 237 129 61 31 17 6  5  1  1  6244
    $ grep "pivot is at middle" tmp$$ | wc
       4504   27024  126112
    $ grep "random 3 : distance =" tmp$$ | wc
       1252   13772   66394
    $ grep "pivot_array(base, nmemb = " tmp$$ | wc
        488    6832   41167
> nmemb.awk : awk script to exhibit the distribution of N

The middle element is chosen 4505 times,
the median of 3 random elements is chosen 1252 times,
and the median of random log2(N) elements is chosen 488 times.
I think that it is good balance.

The following chart exhibits the difference of performance in various -C options.
X axis is log2(N).
Y axis is normalized **elapsed time / Nlog(N)**
where value of quick_hole at N=2^20 is 1.  
![Copt16](https://github.com/leorge/qmisort/wiki/images/Copt16.png)  
> Data is [here](https://github.com/leorge/qmisort/wiki/text/Copt16).  

The function name is corresponded to -C option.
The median of 3 random elements is the fastest.
The median of log2(N) random elements is not effective so as to have expected it.

The following chart exhibits the performance of various type of quicksort.
X axis is log2(N).
Y axis is normalized **elapsed time / Nlog(N)**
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