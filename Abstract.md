Swapping method is redundant.
I have improved
[quicksort](https://en.wikipedia.org/wiki/Quicksort) to use a
[hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps),
then copies decreased in about 2/3.  
[Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)
and excluding continuous elements from partitioning solves
the [issue of repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements).  
Median of
[random](https://github.com/leorge/qmisort/wiki/Random-pivot) 3 elements
[chosen as a pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
prevents from the
[worst cases](https://github.com/leorge/qmisort/wiki/Intentional-input),
however a bit slow.  
[Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is slower than array sort if amount of data exceed size of cache memory,
However, [hybrid quicksort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)
with indirect merge sort is a bit faster than the simplest quicksort.
[QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort),
a hybrid sort of quicksort, indirect merge sort and linear insertion sort,
is the fastest.  
[Stable quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slow.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  