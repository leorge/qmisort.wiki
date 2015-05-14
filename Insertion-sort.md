[**Rewriting now..**]  
It is said that
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm)
is relatively efficient for small array,
and often is used as a part of hybrid sorting.  

There is 2 way to find a location to insert an element into an output array;
[linear search](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm) and
[binary search](https://en.wikipedia.org/wiki/Binary_search_algorithm).
Time complexity of linear search is *O*(*n*^2).
An element is inserted in the searching loop.
Thus, Time complexity of insertion sort with linear search is also *O*(*n*^2).
Time complexity of binary search is *O*(*n*log(*n*)).
However, an element is inserted after the searching loop.
If greater elements are shifted right by `a[i+i]=a[i]`,
time complexity of insertion is *O*(*n*^2).
Thus, time complexity of insertion sort with binary search is still *O*(*n*^2).  

    $ for N in 1000 2000 4000; do src/random.awk $N |
    > Debug/Sort -N $N -iIV 1; sleep 1; done
    arguments : -N 1000 -iIV 1
    qsort(3)        usec = 946    call = 0 compare = 8724    copy = 0
    insert_linear() usec = 5861   call = 1 compare = 241070  copy = 242075
    insert_binary() usec = 2463   call = 1 compare = 8017    copy = 242541
    arguments : -N 2000 -iIV 1
    qsort(3)        usec = 740    call = 0 compare = 19474   copy = 0
    insert_linear() usec = 27561  call = 1 compare = 1008906 copy = 1010913
    insert_binary() usec = 9847   call = 1 compare = 18198   copy = 1011786
    arguments : -N 4000 -iIV 1
    qsort(3)        usec = 1451   call = 0 compare = 42861   copy = 0
    insert_linear() usec = 108013 call = 1 compare = 4046091 copy = 4050101
    insert_binary() usec = 39052  call = 1 compare = 40287   copy = 4051894
[insert_linear](https://github.com/leorge/qmisort/blob/master/insert_linear.c)
: Insertion sort with linear search.  
[insert_binary](https://github.com/leorge/qmisort/blob/master/insert_binary.c)
: Insertion sort with binary search.  

Though comparisons of insert_binary() is the least,
copies are quadratic.
Comparisons and copies of insert_linear() is quadratic.
Thus, time complexity of both insertion sorts are *O*(*n*^2).

In stead of conventional insertion,
I have devised **Nibble Insertion** with no iteration if N <= 16.
Thus, time complexity of nibble insertion is *O*(*n*),
and time complexity of nibble insertion sort with binary search is *O*(*n*log(*n*)).  

A nibble is 4 bits, and it can store an index of array 0 to 0xF
(0x is a prefix of hexadecimal number in C language).
Unsigned long long variable consists of 64 bits, i.e. consists of 16 nibbles: 64/4=16.
Insertion can be described with bit shift operations.  

    mask = ~(unsigned long long)0 << (pos *= DIGIT_WIDTH);  // mask pattern
    index = ((index & mask) << DIGIT_WIDTH)     // make a gap
          | (idx << pos)                        // insert idx
          | (index & ~mask);                    // remained part
Where **idx** is an index of an element in a input array,
and **pos** is a position to insert idx.
pos is changed from nibble position to bit position in the first statement.
DIGIT_WIDTH is bit width 4.  
For example, a sequence of data is "b", "d", "a", "c".
When 3 elements are sorted, index is **0x201**.
Because "a", "b", "d" are at 3rd, 1st, 2nd positions,
indexes are 2, 0, 1.
"c" is the 4th data. Thus, idx is 3,
and must be insert at 3rd position.
Therefore, index should be changed to 0x20**3**1.
pos is 1 at first, because right end position in index is 0.
pos becomes 4 by the operation pos \*= DIGIT_WIDTH in the first statement.
mask becomes 0xFFFFFFFFFFFFFFF0 because ~0 is 0xFFFFFFFFFFFFFFFF
and mask is shifted 4(=pos) bits to left.
In the 2nd statement,
(index & mask) << DIGIT_WIDTH makes 0x2000,
idx << pos makes 0x30,
index & ~mask makes 0x1.
Bit OR of them is 0x2000 + 0x30 + 0x1 = 0x2031.  

The following code reorder pointers of array.  

    for (size_t idx = nmemb; idx > 0; index >>= DIGIT_WIDTH)
        store[--idx] = load[index & MASK_DIGIT];
Where **load** is an input array of pointers,
and **store** is an output array of pointers.
**nmemb** is a number of elements.  

MI sort(Merge Insertion) is a hybrid sorting of merge sort and insertion sort.
Merge sort is switched to insertion sort when N<=16.  
There is 4 types of insertion sort.  

1. Linear search and conventional insertion.
1. Linear search and nibble insertion.
1. Binary search and conventional insertion.
1. Binary search and nibble insertion.

Time complexity of them are *O*(*n*log(*n*)), *O*(*n*^2), *O*(*n*^2), *O*(*n*^2).  
Because, time complexity of binary search is *O*(*n*log(*n*)),
and time complexity of conventional insertion and Linear search are *O*(*n*^2).  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -GkbnKV 1
    arguments : -N 100000 -GkbnKV 1
    qsort(3)         usec = 49148 call = 0     compare = 1536482 copy = 0
    merge_pointer(*) usec = 49130 call = 99999 compare = 1536482 copy = 100011
    mi_psort(*)      usec = 49031 call = 16383 compare = 1639295 copy = 100011
    mi_pnibble(*)    usec = 49180 call = 16383 compare = 1639295 copy = 100011
    mi_pbin(*)       usec = 49118 call = 16383 compare = 1531680 copy = 100011
    mi_pnblbin(*)    usec = 49839 call = 16383 compare = 1531680 copy = 100011
[merge_pointer(\*)](https://github.com/leorge/qmisort/blob/master/imerge_sort.c)
: a simple merge sort.  
[mi_psort(\*)](https://github.com/leorge/qmisort/blob/master/merge_insert.c)
: hybrid sorting of merge sort and conventional insertion sort.  
[mi_pnibble(\*)](https://github.com/leorge/qmisort/blob/master/merge_nblbin.c)
: hybrid sorting of merge sort and nibble insertion sort.  
[mi_pbin(\*)](https://github.com/leorge/qmisort/blob/master/merge_insbin.c)
: hybrid sorting of merge sort and conventional insersion sort with binary search.  
[mi_pnblbin(\*)](https://github.com/leorge/qmisort/blob/master/merge_nblbin.c)
: hybrid sorting of merge sort and nibble insertion sort with binary search.  
Comparisons by binary search is a least,
and Linear search is a most.
Elapsed time (usec =) is unreliable.  

The following chart is accurate elapsed time in various N.
Y axis is normalized **elapsed time / *n*log(*n*)**,
where value of qsort(3) at N=2^20 is 1.  
![insert16](https://github.com/leorge/qmisort/wiki/images/insert16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/insert16).  
They are not so different from each other.  
The following chart is ratios of 4 merge insertion sorts to merge_pointer(\*).  
![VsMergeSort](https://github.com/leorge/qmisort/wiki/images/VsMergePointer.png)  
The simplest merge insertion sort is the fastest.
Nevertheless, when amount of data exceeds cache memory,
difference is very small.
Therefore, I think that entire merge sort is enough for index sorting.  



***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  
