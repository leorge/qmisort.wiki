[**Rewriting now**]  
There is a problem to be examined in choice of pivot:
How many elements to choose median for a pivot.
quick_random() has 5 options to choose a pivot when N>8.
**-C r** option chooses a single random element.
**-C 3** option chooses a median of 3 random elements;
the first element is chosen in the first N/3 elements at random,
and also distances between elements are N/3.
Three pointers p1, p2, p3 hold pointer to them,
and they are compared as below.

    pivot = (comp(p1, p3) < 0 ?
            (comp(p2, p1) < 0 ? p1: (comp(p2, p3) < 0 ? p2 : p3)) :
            (comp(p2, p3) < 0 ? p3: (comp(p2, p1) < 0 ? p2 : p1)));
The following table is the rate of division in partitioning.
Rate is `left/(left+right)` in number of elements.
Range of 0.5 is [0.45, 0.55).
Left index is log2(N).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC 3 -V 2
    > | src/rate.awk | expand -t 5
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

**-C v** option chooses a median of k (default is 5) elements with index table.
k is modified by `(k-1) OR 1` to be odd number.
The first element is chosen in the first N/k elements at random,
and distances between element are also N/k.
The index table holds k pointers,
and partial array is sorted in the side that includes middle element.  

    (c, b, d, a, e)     sort pointers. pivot is the middle pointer d.
    (c, b, e, a, -) {d} save d, move e to the middle, hole is the last.
    (c, b, a, -, e) {d} move e (>d) to the last, move a (<d) to the 3rd.
    (c, b, a, d, e)     restore d then sorted.
    (c, b, a)           sort a partial array before d. next pivot is b.
    (c, a, -)       {b} save b, move a to the 2nd, hole is the 3rd.
    (a, -, c)       {b} move c (>b) to the 3rd, move a (<b) to the first.
    (a, b, c)           restore b then sorted.
          (c)           sort a partial array (c) after b. done.
**-C l** option chooses a median of about log2(n) elements like -V v option;
n is a number of elements in a partition.
log2(n) is modified to odd number as above.
When n=2M, median of 21 elements is not too large.
When n=31, median of 3 elements is not too small.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC 3 -V 2 | src/rate.awk | expand -t 5 | code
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

Key points of quick_random3() are below.  

1. Use of a hole instead of swaps to reduce copies.
1. Asymmetric loop and excluding continuous equal elements from partitioning for repeated data.
1. A pivot is the middle element if N<9(=3*3).
1. Else a pivot is the median of random 3 elements to prevent from *O*(*n*^2) for intentional data.
1. Calls of rand() is limited by the depth of recursion. Default is 3.
1. Reset the random numbers to 0.5 after the recursive calls reached to the limit.

Next step is the hybrid sort.
Thus, here is the goal of entire quicksort.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Random pivot](https://github.com/leorge/qmisort/wiki/Random-pivot)  
[Next] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  