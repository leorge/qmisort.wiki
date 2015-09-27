[**Rewriting now**]  
Indirect sort is not a sorting algorithm,
but a sorting procedure as below.

1. Create an index.
1. Sort the index (pointer sort).
1. Reorder the array by cyclic permutation.
1. Discard the index.

[Index](https://en.wikipedia.org/wiki/Index#Computer_science)
is an array of pointers.
A [pointer](https://en.wikipedia.org/wiki/Pointer_(computer_programming))
holds a memory address of an array element A[x].
The memory address of A[x] is calculated as below.

    base_address_of_A + element_size * offset_x.
A pointer holds the result of calculation,
thus pointer access is simpler than array indexing.
For example,
Compare(p, q) is simpler than Compare(&A[i], &A[j]).
This is a merit of C language.
Byte size of a pointer does not depend on size of the array element,
and cyclic permutation reduces the number of copies to about N,
thus indirect sort is suitable for the large element array.  

The following test compares pointer sort and array sort.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -rD 0 -I q -V 1
    arguments : -N 100000 -rD 0 -I q -V 1
    qsort(3)         usec = 57585 call = 0     compare = 1536115 copy = 0
    quick_random()   usec = 57635 call = 62722 compare = 2063362 copy = 869390
    quick_pmiddle(*) usec = 70717 call = 62722 compare = 2063362 copy = 100007
> [quick_pmiddle](https://github.com/leorge/qmisort/blob/master/quick_middle.c) :
Pointer sorting quicksort called by **-I q** option.

Pivot is the middle element.  
In this project,
function **quick_p**xxxx() is a pointer sorting quicksort using a hole.

-D 0 option inhibits quick_random() to randomize,
thus any random numbers are reset to 0.5,
and entirely the middle elements are chosen as a pivot.
Therefore the number of calls and comparisons are equal each together.
However the number of copies in quick_pmiddle() is reduced to nearly N(=100000).  

Behavior of indirect sort is below.  

    ( a,  c,  d,  b)      Input array enclosed in parentheses.
    [&a, &c, &d, &b]      Create an index enclosed in square brackets.
    [&a, &b, &c, &d]      Sort the index.
                          &a points the 1st element, &b points the 4th element.
                          &c points the 2nd element, &d points the 3rd element.
    ( a,  c,  d,  b)      The 1st destination is the 1st position in the array.
                          Pick up the 1st index '&a' that points the 1st
                          position, that is the destination, thus do nothing.
    ( a,  -,  d,  b) {c}  Next destination is the 2nd position. Pick up the
                          2nd index '&b' that does not points the destination,
                          thus save the 2nd element 'c' to a temporary area {},
                          then the 2nd position becomes a hole '-'.
    ( a,  b,  d,  -) {c}  Picked up index '&b' points the 4th position, thus
                          fill the hole with the 4th element 'b', then the 4th
                          position becomes a next hole.
    ( a,  b,  -,  d) {c}  4th index '&d' points the 3rd position that is not
                          the destination, thus fill the hole with the 3rd
                          element 'd', then the 3rd position becomes a next hole.
    ( a,  b,  c,  d) {-}  3rd index '&c' points the 2nd position that is the
                          destination, thus restore saved 'c' to the hole.
    ( a,  b,  c,  d)      Next destination is the 3rd position. The 3rd index
                          '&c' points the destination, thus do nothing.
    ( a,  b,  c,  d)      Next destination is the 4th position. The 4th index
                          '&d' points the destination, thus do nothing.
    [ ]                   Discard the index.
Elements are moved **cyclic**, { } <-- c <-- b <-- d <-- {c}.  

The following charts exhibits performance in various element size and N
to compare array sort and indirect sort.
X axis is log2(N).
Y axis is normalized **elapsed time / *n*log(*n*)** 
where value of qsort_hole() at N=2^20 in 16 bytes/element is 1.  
![indirect16](https://github.com/leorge/qmisort/wiki/images/indirect16.png)  
![indirect32](https://github.com/leorge/qmisort/wiki/images/indirect32.png)  
![indirect64](https://github.com/leorge/qmisort/wiki/images/indirect64.png)  
![indirect128](https://github.com/leorge/qmisort/wiki/images/indirect128.png)  
![indirect256](https://github.com/leorge/qmisort/wiki/images/indirect256.png)    
![indirect512](https://github.com/leorge/qmisort/wiki/images/indirect512.png)  
![indirect1024](https://github.com/leorge/qmisort/wiki/images/indirect1024.png)    
> [Data](https://github.com/leorge/qmisort/wiki/text/indirect).  

When a size of element is larger than 256 bytes,
quick_pmiddle is faster than quick_random:
This is an advantage of indirect sort.
However,
Indirect sort rises
when **N > 2^18** in **16** and **32** bytes/element,
and when **N > 2^17** in **64** bytes/element.
This is a disadvantage of indirect sort.
Size of cache memory cause this behavior.
My PC has 9MiB cache and size of a pointer is 8 bytes;
log2(9\*1024\*1024/(16+8))=**18.58** in 16 bytes/element,
log2(9\*1024\*1024/(32+8))=**17.85** in 32 bytes/element,
and log2(9\*1024\*1024/(64+8))=**17.00** in 64 bytes/element.
I guess when all of data can't stay in cache memory,
memory stall comes up and performance falls.
Array sort is flat while element size is small,
because partition is shrunk enough for cache memory after several divisions.
**Space locality** is a merit of array sorting quicksort.  
If an external benchmark tool works to measure performances,
it shares cache memory thus indirect sort might rise at another point by
[observer effect](https://en.wikipedia.org/wiki/Observer_effect_(information_technology)).  

Reference :  
[Donald Knuth](https://en.wikipedia.org/wiki/Donald_Knuth).
The Art of Computer Programming,
Volume 3: Sorting and Searching,
Second Edition,
Exercise 5.2-10.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  