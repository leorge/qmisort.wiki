[**Writing now**]  
[**Working on Java**]  
The probability of quadratic time complexity can not be reduced to **zero** by the depth of recursion.  
I suggest to **XXXXXXXXXX** to make quicksort secure.




The following chart exhibits relative performance of various type of quicksort.
X axis is log2(N).
Y axis is normalized **elapsed time / *n*log2(*n*)**
where value of quick_hole at N=2^20 is 1.  
![qsort16](https://github.com/leorge/qmisort/wiki/images/qsort16.png)  
> Data is [here](https://github.com/leorge/qmisort/wiki/text/qsort16).  

qsort is GNU library.
qsort_first, qsort_middle, qsort_med3 are conventional quicksort using swaps and slower than qsort.
quick_hole and quick_random are using a hole and faster than qsort.
quick_hole, is the fastest because of simpleness, but unguarded.
quick_random is the second fastest, and **secure**.  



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


Key points of the new quicksort are below.  

1. Use of a hole instead of swaps to reduce copies.
1. Asymmetric loop and excluding continuous equal elements from partitioning for repeated data.
1. If N>=9(=3\*3) a pivot is the median of random 3 elements
to prevent from quadratic time complexity for intentional data.
1. A pivot is the middle element if N<9.
1. Randomization is limited by the depth of recursion. Default depth is 3.
1. Reset the random numbers to 0.5 after the recursive calls reached to the limit.
1. **XXXXXXXXXXXXX** to make quicksort secure.

Next step is the hybrid sort.
Thus, here is the goal of entire quicksort.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  