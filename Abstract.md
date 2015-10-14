I improved
[quicksort](https://en.wikipedia.org/wiki/Quicksort) fast and secure.  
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
[intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input) data,
however a bit slower than the simplest quicksort.  


Merge sort and quicksort are complementary to each other as described later,
[hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)
of quicksort and 
[indirect](https://github.com/leorge/qmisort/wiki/Indirect-sort)
merge sort is good combination.

Experimentally, the number of comparisons in merge sort is less than in quicksort.
On the contrary, the number of copies in merge sort is much more than in quicksort.
reduce the number of copies to about N.
However, if whole array size exceeds size of cache memory,
indirect sort becomes slower than array sort.
however 
with indirect merge sort
 is a bit faster than the simplest quicksort.
[QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort),
a hybrid sort of quicksort, indirect merge sort and linear insertion sort,
is the fastest.  
[Stable quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slow.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  