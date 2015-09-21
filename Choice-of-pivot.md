[**Rewriting now**]  
2 problems to be examined are left in hybrid sort:
How many elements to choose median for a pivot,
and when should quicksort be changed to merge sort.  
quick_hybrid() has 4 options to choose a pivot.
**-C r** option chooses a single random element.
**-C 3** option chooses a median of random 3 elements;
the first element is chosen in the first N/3 elements at random,
and distances between element also are N/3.
Three pointers p1, p2, p3 hold pointer to them,
and compared as below.

    pivot = (comp(p1, p3) < 0 ?
            (comp(p2, p1) < 0 ? p1: (comp(p2, p3) < 0 ? p2 : p3)) :
            (comp(p2, p3) < 0 ? p3: (comp(p2, p1) < 0 ? p2 : p1)));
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
