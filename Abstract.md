I have devised an algorithm to make conventional quicksort faster.
[Hole](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
reduce copies about 2/3 than swaps that needs three copies to exchange two elements.
[Time complexity](https://github.com/leorge/qmisort/wiki/Time-complexity)
of asymmetric search and excluding continuous elements from partitioning solve repeated data issue.
[Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
from random log2(N) elements prevent from worst case while N is large.
[Hybrid sorting](https://github.com/leorge/qmisort/wiki/QM-sort)
with double index merge sort is efficient
because complexity of merge sort is less than quicksort in the worst case.  
However,
[Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)
is slower than array sorting when amount of data exceed size of cache memory,
[Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)
is not so efficient,
[Stable quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort)
is slower than merge sort.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
