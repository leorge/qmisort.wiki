[**Rewriting now..**]  
[insert_sort()](https://github.com/leorge/qmisort/blob/master/insert_sort.c)
: Insertion sort  

It is said that the
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm)
is relatively efficient for small array,
and often is used as a part of hybrid sorting.  

There is 2 way to find a location to insert an element in an output array.
Search a location from the first element to the last element can make insertion sort to be stable.
However, time complexity to search is
[quadratic](https://en.wikipedia.org/wiki/Insertion_sort#Best.2C_worst.2C_and_average_cases):
*O*(*n*^2).
Because, when length of output array is m, m/2 elements would be compared.
Thus, time complexity to search is (1+2+...+(n-1))/2 = n(n-1)/4 = *O*(*n*^2).
It can be reduced to *O*(*n*log*n*) by binary search.
Nevertheless, stability is lost.

Time complexity to insert is *O*(*n*^2).
Because when length of output array is m, m/2 elements would be moved right.
I have devised **Nibble Insertion Sort** to insert an element in one statement if N <= 16.
A nibble is 4 bits, and it can store an index of array 0 to 0xF.
Unsigned long long variable consists of 64 bits, and it can store 16 nibbles: 64/4=16.
Insertion can be described in one statement as below.  

    mask = ~(unsigned long long)0 << (pos *= DIGIT_WIDTH);
    index = ((index & mask) << DIGIT_WIDTH)     // make a gap
          | (idx << pos)                        // insert idx
          | (index & ~mask);                    // remained part
Where **idx** is an index of an input array,
and **pos** is a positon to insert.
pos is changed from nibble position to bit position in the first statement.
DIGIT_WIDTH is bit width 4.  
For example, a sequence of data is "b", "d", "a", "c".
When 3 elements are sorted
**index** is 0x201 (0x is a prefix of hexadecimal number in C language).
Because "a", "b", "d" are at 3rd, 1st, 2nd positions,
indexes are 2, 0, 1.
Thus **index** is 0x201.
"c" is the 4th data, then **idx** is 3,
and must be insert at 3rd position.
**index** should be changed to 0x2031.
**pos** is 1 at first,
and becomes 4 by the operation pos \*= DIGIT_WIDTH in the first statement.
**mask** is 0xFFFFFFFFFFFFFFF0 because ~0 is 0xFFFFFFFFFFFFFFFF,
and is shifted 4(=pos) bits to left.
In the 2nd statement,
(index & mask) << DIGIT_WIDTH makes 0x2000,
idx << pos makes 0x30,
index & ~mask makes 0x1.
Bit OR of them is 0x2000 + 0x30 + 0x1 = 0x2031.  
Note that the statement to insert has no iteration.
Therefore, the time complexity to insert is ***O*(1)**,
and the time complexity of nibble insertion for *n* elements is ***O*(*n*)**.  

The following code reorder pointers of array.  

    for (size_t idx = nmemb; idx > 0; index >>= DIGIT_WIDTH)
        store[--idx] = load[index & MASK_DIGIT];
Where **load** is an input array of pointers,
and **store** is an output array of pointers.
**nmemb** is a number of elements: mmemb <= 16.
Time complexity to insert is *O*(*n*).
Therefore, time complexity of nibble insertion is *O*(*n*).

There is 3 types of insertion sort.  

1. Binary search and nibble insertion.
1. Binary search and conventional insertion.
1. Simple search and nibble insertion.
1. Simple search and conventional insertion.

Time complexity of them are *O*(*n*log(*n*)), *O*(*n*^2), *O*(*n*^2), *O*(*n*^2).  
Because, time complexity of binary search is *O*(*n*log(*n*)),
and time complexity of conventinal insertion and simple search are *O*(*n*^2). 

Insertion sort ....  with merge sort.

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
Comparisons by binary search is the less than by Simple search.
Elapsed time (usec =) is unreliable.  

Sorted data in reverse order is a worst case for insertion sort.  

    $ N=100000; seq -w $N -1 1 | Debug/Sort -N $N -GkbnKV 1
    arguments : -N 100000 -GkbnKV 1
    qsort(3)         usec = 20463 call = 0     compare = 853904  copy = 0
    merge_pointer(*) usec = 15435 call = 99999 compare = 853904  copy = 150000
    mi_psort(*)      usec = 20301 call = 16383 compare = 1213232 copy = 150000
    mi_pnibble(*)    usec = 21730 call = 16383 compare = 1213232 copy = 150000
    mi_pbin(*)       usec = 17834 call = 16383 compare = 862096  copy = 150000
    mi_pnblbin(*)    usec = 16247 call = 16383 compare = 862096  copy = 150000
Performance is better than the random data.

The following charts are accurate elapsed time in 2 sizes and N.  
![insert16](https://github.com/leorge/qmisort/wiki/images/insert16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/insert16).  
[pqsort(*)](https://github.com/leorge/qmisort/blob/master/index.c)
 : Pointer sort of qsort(3) to compare with other pointer sortings.  
![insert64](https://github.com/leorge/qmisort/wiki/images/insert64.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/insert64).  
**MI sort**,
hybrid sorting of **M**erge and **I**nsertion sort,
are not so different from each other.
The following table is ratio of elapsed time in **percent** where merge_pointer(\*) is 100%.
Head line is log2(n).  

    size=16    12  13  14  15  16  17  18  19  20  21  22  23  24
    mi_psort   95  93  94  95  94  96  96  97  97  97  98  98  98
    mi_pnibble 96  94  95  95  96  97  95  98  99  100 100 100 100
    mi_pbin    101 100 100 100 101 101 98  100 100 100 100 100 100
    mi_pnblbin 96  95  95  96  98  97  94  97  98  98  98  98  98

    size=64    12  13  14  15  16  17  18  19  20  21  22  23  24
    mi_psort   93  94  95  95  96  97  97  95  97  99  98  99  99
    mi_pnibble 95  96  96  97  98  99  101 96  99  100 100 101 100
    mi_pbin    100 101 100 101 101 104 103 98  100 100 100 100 100
    mi_pnblbin 93  95  97  96  97  98  100 95  98  99  98  99  99
Spread of measurement is within 2%.
mi_psort(\*) and mi_pnblbin(\*) are a bit faster while N < 1M.
However, other measurement factor should be estimated.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  