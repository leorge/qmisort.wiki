Any sorting algorithms can be stable.
There is 2 types of array passed to a sorting function in C language.
One is continuous elements, another is array of pointers.  
The former is easy, and requires no more working area.
It's enough to insert one step in front of reordering in the index sorting.

1. Make index
1. Sort index (pointer sorting)
1. Sort equal elements by **address**
1. Reorder array elements

3rd step make any algorithm to be stable.  

The latter require an array of the following struct.

    struct {
        size_t  index;          // 0..N-1
        void    *pointer;       // address of an element
    }

1. Make an array of it
1. Sort the array (array sorting)
1. Sort equal elements by **index**
1. Restore pointers
1. Discard the array

Compare them.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -aQsSV 1 | tee tmp$$
    arguments : -N 100000 -aQsSV 1
    qsort(3)          usec = 49504 call = 0     compare = 1536519 copy = 0
    array_sort()      usec = 53323 call = 17036 compare = 1668256 copy = 399743
    pointer_sort(*)   usec = 52470 call = 17036 compare = 1668256 copy = 100007
    stable_array()    usec = 57169 call = 17036 compare = 1668256 copy = 100007
    stable_pointer(*) usec = 81947 call = 69938 compare = 1768255 copy = 552858



[stable_array()](https://github.com/leorge/qmisort/blob/master/index_sort.c).  
[stable_pointer(*)](https://github.com/leorge/qmisort/blob/master/array_sort.c)  

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Measurement](https://github.com/leorge/qmisort/wiki/Measurement)  
[Next] :  