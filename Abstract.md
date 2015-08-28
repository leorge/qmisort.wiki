Swapping method is redundant.
I improved
[quicksort](https://en.wikipedia.org/wiki/Quicksort) to use a
[hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps),
then copies are reduced about 2/3.  
[Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)
and excluding continuous elements from partitioning solves
the issue of [repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
simply.  
[Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
as median of **random** 3 elements in the array prevents from the worst cases,
however a bit slow.  
[Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is slower than array sort if amount of data exceed size of cache memory,
However, [hybrid quicksort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)
with indirect merge sort is a bit faster than the simplest quicksort.
[QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)
is hybrid sort of quicksort, indirect merge sort and linear insertion sort,
is the fastest.  
[Stable Quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slow.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
