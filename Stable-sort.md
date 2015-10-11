[**Rewriting now**]  
This page is an additional experiment.  

Any sorting algorithms can be a stable sort.
There are 2 types of array structure passed to a sorting function in C language.
One is continuous elements, another is an array of pointers.  
It is easy for the former type,
insert one step between pointer sort and reordering in the
[indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
as below.

1. Make an index
1. Sort the index (pointer sort)
1. **Sort equal elements by address**
1. Reorder array elements
1. Discard the index

3rd step make the algorithm to be stable.
Indirect sort requires an *O*(*n*) index as a work space.

The latter type requires an array of the following structure.

    struct {
        size_t  index;          // 0..N-1
        void    *pointer;       // address of an element
    }

1. Make an array of struct
1. Sort the array (array sort)
1. **Sort equal elements by index**
1. Restore pointers
1. Discard the array of struct

The following charts exhibits performance in various element size and N
where elapsed time of qsort_hole() at N=2^20=1M is 1.
![stable16](https://github.com/leorge/qmisort/wiki/images/stable16.png)  
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Double index merge sort. Stable sort.  
[merge_pointer(\*)](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Merge sort for an array of pointers. Stable sort.  
[stable_array()](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
Stable Quicksort for an array of continuous elements.  
[stable_pointer(*)](https://github.com/leorge/qmisort/blob/master/array_sort.c) :
Stable Quicksort for an array of pointers.  
![stable64](https://github.com/leorge/qmisort/wiki/images/stable64.png)  
![stable256](https://github.com/leorge/qmisort/wiki/images/stable256.png)  
Data is here : [16](https://github.com/leorge/qmisort/wiki/text/stable16),
[64](https://github.com/leorge/qmisort/wiki/text/stable64),
[256](https://github.com/leorge/qmisort/wiki/text/stable1024) bytes/element.  
For an array of continuous elements,
imerge_sort() is a bit faster than stable_array().
stable_array() requires an index,
and imerge_sort() requires double index.  
For an array of pointers,
stable_pointer(\*) is slower than merge_pointer(\*).
stable_pointer(\*) requires an array of struct,
and merge_pointer(\*) requires a copy of index.
Therefore, **merge_pointer(\*)** is better.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  
[Next] :  [Measurement](https://github.com/leorge/qmisort/wiki/Measurement)
