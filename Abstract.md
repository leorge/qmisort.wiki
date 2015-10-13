I improved
[quicksort](https://en.wikipedia.org/wiki/Quicksort) fast and safety.
[Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
reduces the number of copies in about 1/3.
The simplest new quicksort is about 10% faster than conventional quicksort.
[Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)
and excluding continuous elements between two sub-partitions solves
the [issue of repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements).  
Median of
3 [random](https://github.com/leorge/qmisort/wiki/Random-pivot) elements
[as a pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
avoid
[intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input),
however a bit slower than the simplest quicksort.  
[Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is slower than array sort if whole array size in byte exceeds size of cache memory,
However, [hybrid quicksort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)
with indirect merge sort is a bit faster than the simplest quicksort.
[QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort),
a hybrid sort of quicksort, indirect merge sort and linear insertion sort,
is the fastest.  
[Stable quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slow.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  