[**Rewriting now**]  
[Indirect sort](http://en.wikipedia.org/wiki/Sorting_algorithm#Memory_usage_patterns_and_index_sorting)
reduce copies to nearly N.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -rD 0 -I q -V 1
    arguments : -N 100000 -rD 0 -I q -V 1
    qsort(3)         usec = 57585 call = 0     compare = 1536115 copy = 0
    quick_random()   usec = 57635 call = 62722 compare = 2063362 copy = 869390
    quick_pmiddle(*) usec = 70717 call = 62722 compare = 2063362 copy = 100007
[quick_pmiddle](https://github.com/leorge/qmisort/blob/master/quick_middle.c) :
Quicksort called by **-I q** option.
Pivot is the median element.  

quick_random() doesn't use rand() function because -D 0 option inhibits it
and random number is reset to 0.5 in the range [0.0, 1.0).
Thus, calls and comparisons are the same:
However, copis of quick_pmiddle() is nearly to N(=100000).  

[Index](https://en.wikipedia.org/wiki/Index#Computer_science)
is an array of pointers in C language.
A [pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))
holds a memory address of a variable,
an array element,
base address of an array,
entry point of a function
and so on.
Therefore,
CPU instructions to access with a pointer \*p is shorter than array indexing A[x].
To access A[x],
memory address is calculated as below.
A pointer holds the result of it.  

    base_address_of_array + element_size * offset_x.  

Procedure of indirect sort is below.  

1. Make an index
1. Sort the index (pointer sort)
1. Reorder array with **cyclic permutation**
1. Discard the index

Example of indirect sort is below.  

    ( a,  c,  d,  b)      Initial array.
    [&a, &c, &d, &b]      Make an index.
    [&a, &b, &c, &d]      Sort the index.
    ( a,  c,  d,  b)      Pick up 1st index '&a' that points 1st element.
                          Do nothing.
    ( a,  -,  d,  b) {c}  Pick up 2nd index '&b' that point 4th element.
                          Remove 2nd element 'c' from array to a stock yard.
    ( a,  b,  d,  -) {c}  Move 4th element 'b' to 2nd position.
    ( a,  b,  -,  d) {c}  4th index '&d' points 3rd element,
                          Move 3rd element 'd' to 4th position.
    ( a,  b,  c,  d)      3rd index '&c' points 2nd element.
                          That is the picked up position.
                          Thus, restore saved 'b' to 2nd position.
    ( a,  b,  c,  d)      Pick up 3rd index '&c' that points 3rd element.
                          Do nothing.
    ( a,  b,  c,  d)      Pick up 4th index '&d' that points 4th element.
                          Do nothing.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  

The following charts exhibits performance in various element size and N
to compare array sort and indirect sort.
Y axis is normalized **elapsed time / *n*log(*n*)** 
where value of qsort_hole() at N=2^20 in 16 bytes/element is 1.  
![index16](https://github.com/leorge/qmisort/wiki/images/index16.png)  
![index64](https://github.com/leorge/qmisort/wiki/images/index64.png)  
![index256](https://github.com/leorge/qmisort/wiki/images/index256.png)    
![index1024](https://github.com/leorge/qmisort/wiki/images/index1024.png)    
Raw data : [here](https://github.com/leorge/qmisort/wiki/text/index).  

Indirect sorts are faster than array sort when the size of element is greater than 256 bytes.
This is a merit of indirect sort.
However,
Indirect sort rises
when **N > 2^18** in **16** bytes/element,
and when **N > 2^17** in **64** bytes/element.
This is a demerit of indirect sort.
Size of cache memory cause this behavior.
My PC has 9MiB and sizeof(void \*) is 8;
log2(9\*1024\*1024/(**16**+8))=**18.58**,
and log2(9\*1024\*1024/(**64**+8))=**17.00**.
I guess when all of data can't stay in cache memory,
memory stall comes up.
Array sort is flat while element size is small,
because partition is shrinked enough for cache memory after several divisions.
**Space locality** is a merit of array sort of quicksort.  
If an external benchmark tool is used to measure performances,
it shares cache memory and indirect sort might rise at another point by
[observer effect](https://en.wikipedia.org/wiki/Observer_effect_(information_technology)).
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Random pivot](https://github.com/leorge/qmisort/wiki/Random-pivot)  
[Next] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  