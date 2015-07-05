I have improved an implementation of 
[Quicksort](https://en.wikipedia.org/wiki/Quicksort)
in [C language](http://en.wikipedia.org/wiki/C_(programming_language)).
[Hole scheme](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
reduces copies about 2/3 from swap scheme.
[Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)
and excluding continuous elements from partitioning solves
the issue of [repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
simply.
[Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
from **random** 3 elements in the array prevents from the worst cases.
[Hybrid sorting](https://github.com/leorge/qmisort/wiki/QM-sort)
with indirect sorting of merge sort is fast.  
However, entire
[indirect sorting](https://github.com/leorge/qmisort/wiki/Indirect-sorting)
is slower than array sorting if amount of data exceed size of cache memory,
[QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)
is a bit efficient,
[Stable Quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slow.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
