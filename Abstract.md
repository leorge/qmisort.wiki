I have devised an algorithm to make conventional quicksort faster.  
The conventional swap needs three copies to exchange two elements.
I have devised a [hole](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
method that exchange one element by one copying.
As a result, the copies are reduced in about 2/3.  
I have devised [asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)
with excluding continuous elements
from partitioning to resolve a few data issue.  
I have devised a [log2 selection](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
that picks up random log2(N) elements
and chooses a median element in it as a pivot.
In most cases while N is big this choice can get a good pivot and escape from bad case.  
When N becomes small,
quicksort is [changed](https://github.com/leorge/qmisort/wiki/QM-sort)
to double index merge sort,
because complexity of merge sort in the worst case is *O*(N).  
[Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)
become slower than array sorting when amount of data exceed cache memory.  
[Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)
is not so effective.  
[Stable quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort)
is slower than merge sort.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  