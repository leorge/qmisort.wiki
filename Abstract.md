I have improved an implementation of 
[Quicksort](https://en.wikipedia.org/wiki/Quicksort)
in [C language](http://en.wikipedia.org/wiki/C_(programming_language)).
[Hole scheme](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
reduces copies about 2/3 from swaps that needs three copies to exchange two elements.
[Asymmetric search](https://github.com/leorge/qmisort/wiki/Time-complexity)
and excluding continuous elements from partitioning solves
the [repeated a several data issue](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
simply.
[Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
from random log2(N) elements is efficient,
and prevents from worst cases while a number of elements N is large.
[Hybrid sorting](https://github.com/leorge/qmisort/wiki/QM-sort)
with double index merge sort is efficient.
However,
[Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)
is slower than array sorting when amount of data exceed size of cache memory,
[Insertion sort](https://github.com/leorge/qmisort/wiki/Insertion-sort)
is a bit efficient,
[Stable Quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort)
is slower than merge sort.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  