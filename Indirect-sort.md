[**editing now**]  
Indirect sort reduces the number of copies to about N.
The procedure is below.

1. Create an array of pointers to each array element.
1. Sort the array (pointer sort).
1. Reorder the array elements by cyclic permutation.
1. Discard the array of pointers.

A [pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))
holds a memory address of an array element A[x].
The memory address is calculated in the following formula.

    base_address_of_A + element_size * offset_x.
A pointer holds the result of calculation,
thus memory access with a pointer \*p is faster than A[x].
Size of a pointer does not depend on size of an array element,
thus indirect sort is suitable for large element array.  

The following test compares indirect sort and array sort.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -rC r -D 0 -I q -V 1
    arguments : -N 100000 -rC r -D 0 -I q -V 1
    qsort(3)         usec = 54928 call = 0     compare = 1536288 copy = 0
    quick_random()   usec = 58448 call = 63043 compare = 1952077 copy = 878141
    quick_pmiddle(*) usec = 64000 call = 63043 compare = 1952077 copy = 100010
> [quick_pmiddle](https://github.com/leorge/qmisort/blob/master/quick_middle.c) :
Pointer sorting quicksort called by **-I q** option.
Pivot is the middle element.  
In this project,
function **quick_p**xxxx() is a pointer sorting quicksort using a hole.

The number of copies in quick_pmiddle() is reduced to nearly N,
although the number of calls and comparisons are equal each together.
-D 0 option inhibits quick_random() to randomize,
thus any random numbers are reset to 0.5,
and entirely the middle elements are chosen as a pivot.

Behavior of indirect sort is below.  

    ( a,  c,  d,  b)      Input array enclosed in parentheses.
    [&a, &c, &d, &b]      Create an index enclosed in square brackets.
    [&a, &b, &c, &d]      Sort the index.
                          &a points the 1st element, &b points the 4th element.
                          &c points the 2nd element, &d points the 3rd element.
    ( a,  c,  d,  b)      The 1st destination is the 1st position in the array.
                          Pick up the 1st index '&a' it points the 1st
                          position, it is the destination, thus do nothing.
    ( a,  -,  d,  b) {c}  Next destination is the 2nd position. Pick up the
                          2nd index '&b' it does not points the destination,
                          thus save the 2nd element 'c' to a temporary area {},
                          then the 2nd position becomes a hole '-'.
    ( a,  b,  d,  -) {c}  Picked up index '&b' points the 4th position, thus
                          fill the hole with the 4th element 'b', then the 4th
                          position becomes a next hole.
    ( a,  b,  -,  d) {c}  4th index '&d' points the 3rd position it is not
                          the destination, thus fill the hole with the 3rd
                          element 'd', then the 3rd position becomes a next hole.
    ( a,  b,  c,  d) {-}  3rd index '&c' points the 2nd position it is the
                          destination, thus restore saved 'c' to the hole.
    ( a,  b,  c,  d)      Next destination is the 3rd position. The 3rd index
                          '&c' points the destination, thus do nothing.
    ( a,  b,  c,  d)      Next destination is the 4th position. The 4th index
                          '&d' points the destination, thus do nothing.
    [ ]                   Discard the index.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  

The following charts exhibits relative performance in various element size and N
to compare array sort and indirect sort.
Y axis is normalized **elapsed time / *n*log2(*n*)** 
where value of qsort_hole() at N=2^20 in 16 bytes/element is 1.
X axis is log2(N).  
![indirect16](https://github.com/leorge/qmisort/wiki/images/indirect16.png)  
![indirect32](https://github.com/leorge/qmisort/wiki/images/indirect32.png)  
![indirect64](https://github.com/leorge/qmisort/wiki/images/indirect64.png)  
![indirect128](https://github.com/leorge/qmisort/wiki/images/indirect128.png)  
![indirect256](https://github.com/leorge/qmisort/wiki/images/indirect256.png)    
![indirect512](https://github.com/leorge/qmisort/wiki/images/indirect512.png)  
![indirect1024](https://github.com/leorge/qmisort/wiki/images/indirect1024.png)    
> [Data](https://github.com/leorge/qmisort/wiki/text/indirect).  

quick_pmiddle is faster than quick_random as expected
if a size of element is larger than 256 bytes,
this is an advantage of indirect sort to array sort.  
However line of indirect sort rises if N is large.
I guess the reason is size of cache memory.
when whole data cannot stay in cache memory,
memory stall comes up and the performance falls.  
The following table exhibits the boundaries in various N.
The calculating formula is **log2(cache_size / (element_size + pointer_size))**.
CPU of My PC is AMD FX-8300 which has 10MiB cache:
L2 cache is 2MiB/2core and L3 cache is 8MiB.
Thus, cache size is 10Mib=10\*1024\*1024=**10485760** bytes.
Pointer size is sizeof(void \*)=**8** bytes.

     16    32    64    128   256   512  1024 [bytes/element]
    ----  ----  ----  ----  ----  ----  ----
    18.7  18.0  17.2  16.2  15.3  14.3  13.3
Rising points are around the boundaries.

On the contrary,
array sort is flat while element size is small,
because partition is shrunk enough for cache memory after several divisions.
**Space locality** is an advantage of array sort to indirect sort.  

If an external benchmark tool works to measure performances,
it shares cache memory thus indirect sort may rise at another point by
[observer effect](https://en.wikipedia.org/wiki/Observer_effect_(information_technology)).  
<!-- http://www.cpu-world.com/CPUs/Bulldozer/AMD-FX-Series%20FX-8300.html -->
<!-- Reference :  
[Donald Knuth](https://en.wikipedia.org/wiki/Donald_Knuth).
The Art of Computer Programming,
Volume 3: Sorting and Searching,
Second Edition,
Exercise 5.2-10.  -->
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  