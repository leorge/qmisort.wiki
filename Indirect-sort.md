Indirect sort reduces the number of copies to about N.
The procedure is below.

1. Create an index which consists of pointers to each array element.
1. Sort the index.
1. Reorder the array elements by cyclic permutation.
1. Discard the index.

A [pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))
holds an memory address of array element A[x].
That is calculated in the following formula.

    base_address_of_A + element_size * offset_x.
Thus memory access with a pointer is faster than indexed array.  
Size of a pointer does not depend on size of an array element,
thus indirect sort is suitable for large element array.  

The following test compares indirect sort to array sort.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -rC r -D 0 -I q -V 1
    arguments : -N 100000 -rC r -D 0 -I q -V 1
    qsort(3)         usec = 54928 call = 0     compare = 1536288 copy = 0
    quick_random()   usec = 58448 call = 63043 compare = 1952077 copy = 878141
    quick_pmiddle(*) usec = 64000 call = 63043 compare = 1952077 copy = 100010
> [quick_pmiddle](https://github.com/leorge/qmisort/blob/master/quick_middle.c) :
Indirect sorting quicksort called by **-I q** option.
Pivot is the middle element.  
-D 0 option inhibits quick_random() to randomize,
thus any random numbers are reset to 0.5,
and entirely the middle elements are chosen as a pivot.
In this project,
function **quick_p**xxxx() is a pointer sorting quicksort using a hole.

The number of copies in quick_pmiddle() is reduced to nearly N,
although the number of calls and comparisons are equal each together.
Note that quick_random() is faster than quick_pmiddle() at a glance.
That is, the access speed of array sort may be 10 times faster than indirect sort.

Behavior of indirect sort is below.  

    ( A,  C,  D,  B)      Input array enclosed in parentheses.
    [&A, &C, &D, &B]      Create an index enclosed in square brackets.
    [&A, &B, &C, &D]      Sort the index.
                          &A points the 1st element, &B points the 4th element.
                          &C points the 2nd element, &D points the 3rd element.
    ( A,  C,  D,  B)      Pickup the 1st pointer &A which points the 1st
                          element, thus do nothing.
    ( A,  -,  D,  B) {C}  Pickup the 2nd pointer &B which doesn't points the
                          2nd element, thus save the 2nd element C to {},
                          then the 2nd position becomes a hole '-'.
    ( A,  B,  D,  -) {C}  Picked &B points the 4th element,
                          thus move the 4th element B to the hole,
                          then the 4th position becomes a next hole.
    ( A,  B,  -,  D) {C}  4th pointer &D points the 3rd element,
                          thus move the 3rd element D to the hole,
                          then the 3rd position becomes a next hole.
    ( A,  B,  C,  D) {-}  3rd pointer &C points the 2nd element,
                          it is the destination,
                          thus restore saved C to the hole.
    ( A,  B,  C,  D)      Pick up the 3rd pointer &C which points the 3rd
                          element, thus do nothing.
    ( A,  B,  C,  D)      Pick up the 4th pointer &D which points the 4th
                          element, thus do nothing.
    [ ]                   Discard the index.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  

The following charts exhibits relative performance
to compare array sort and indirect sort
in various element size and N.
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

quick_pmiddle is faster than quick_random
if a size of element is larger than 256 bytes as expected.
However line of indirect sort rises if N is small
although line of array sort is flat.
I guess the reason is
[cache memory](https://en.wikipedia.org/wiki/CPU_cache):
when whole data cannot stay in cache memory,
memory stall comes up and the performance falls.  
The following table exhibits the maximum N to stay in cache memory in various element size.
The calculating formula is **log2(cache_size / (element_size + pointer_size))**.
CPU of My PC is AMD FX-8300 which has 10MiB cache:
L2 cache is 2MiB/2core and L3 cache is 8MiB.
Thus, cache size is 10Mib=10\*1024\*1024=**10485760** bytes.
Pointer size is **8** bytes in 64 bits application program.

     16    32    64    128   256   512  1024 [bytes/element]
    ----  ----  ----  ----  ----  ----  ----
    18.7  18.0  17.2  16.2  15.3  14.3  13.3
Rising points in the charts above are around them.

On the contrary,
lines of array sort is flat while element size is small,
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