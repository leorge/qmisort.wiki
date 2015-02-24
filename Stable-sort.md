Any sorting algorithms can be stable sort.
There are 2 types of array passed to a sorting function in C language.
One is continuous elements, another is array of pointers (index).  
The former is easy.
Insert one step between pointer sorting and reordering in the
[index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting).

1. Make an index
1. Sort index (pointer sorting)
1. **Sort equal elements by address**
1. Reorder array elements
1. Discard the index

3rd step make any algorithm to be stable.
Index sorting requires an index as a work space.

The latter requires an array of the following struct like the index sorting.

    struct {
        size_t  index;          // 0..N-1
        void    *pointer;       // address of an element
    }

1. Make an array of struct
1. Sort the array (array sorting)
1. **Sort equal elements by index**
1. Restore pointers
1. Discard the array of struct

The following charts are various N and size of an element.  
![stable16](https://github.com/leorge/qmisort/wiki/images/stable16.png)  
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Double index merge sort. Stable sort.  
[merge_pointer(\*)](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Merge sort for an array of pointers. Stable sort.  
[stable_array()](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
Stable quicksort for an array of continuous elements.  
[stable_pointer(*)](https://github.com/leorge/qmisort/blob/master/array_sort.c) :
Stable quicksort for an array of pointers.  
![stable64](https://github.com/leorge/qmisort/wiki/images/stable64.png)  
![stable256](https://github.com/leorge/qmisort/wiki/images/stable256.png)  
Data is here : [16](https://github.com/leorge/qmisort/wiki/text/stable16),
[64](https://github.com/leorge/qmisort/wiki/text/stable64),
[1024](https://github.com/leorge/qmisort/wiki/text/stable1024) bytes.  
For an array of continuous elements,
stable_array() is a bit faster than imerge_sort().
stable_array() requires an index,
and imerge_sort() requires double index.
Therefore, **stable_array()** is better.  
For an array of pointers,
stable_pointer(\*) is slower than merge_pointer(\*).
stable_pointer(\*) requires an array of struct,
and merge_pointer(\*) requires a copy of index.
Therefore, **merge_pointer(\*)** is better.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Measurement](https://github.com/leorge/qmisort/wiki/Measurement)  
[Next] :  