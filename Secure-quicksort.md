[** Writing now**]  
The probability of quadratic time complexity can not be reduced to zero by the depth of recursion.
However there is a way to prevent from stack-overflow.
The following list is the final pseudo code for entire quicksort.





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
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  