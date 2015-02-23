Any sorting algorithms can be stable.
There is 2 types of array passed to a sorting function in C language.
One is continuous elements, another is array of pointers.  
The former is easy.
Insert one step between pointer sorting and  reordering in the
[index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting).

1. Make index
1. Sort index (pointer sorting)
1. **Sort equal elements by address**
1. Reorder array elements
1. Discard the index

3rd step make any algorithm to be stable.
This require an array of index as a work space.

The latter require an array of the following struct like the index sorting.

    struct {
        size_t  index;          // 0..N-1
        void    *pointer;       // address of an element
    }

1. Make an array of struct
1. Sort the array (array sorting)
1. **Sort equal elements by index**
1. Restore pointers
1. Discard the array

The following charts are various N and size of an element.  
![stable64](https://github.com/leorge/qmisort/wiki/images/stable64.png)  
[stable_array()](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
Stable sort for an array of continuous elements.  
[stable_pointer(*)](https://github.com/leorge/qmisort/blob/master/array_sort.c) :
Stable sort for an array of pointers.  
![stable256](https://github.com/leorge/qmisort/wiki/images/stable256.png)  
![stable1024](https://github.com/leorge/qmisort/wiki/images/stable1024.png)  
stable_pointer(\*) appears expensive.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Measurement](https://github.com/leorge/qmisort/wiki/Measurement)  
[Next] :  