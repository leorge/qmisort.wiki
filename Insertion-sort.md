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
Because, when length of output array is m, m/2 elements are compared in probability.
Thus, time complexity to search is (1+2+...+(n-1))/2 = n(n-1)/4 = *O*(*n*^2).
It can be reduced to *O*(*n*log*n*) by binary search.
Nevertheless, stability is lost.

Time complexity to insert is *O*(*n*^2).
Because when length of output array is m, m/2 elements should be moved right in probability.
I have devised **Nibble Insertion Sort** to reduce the complexity when N <= 16.
A nibble is 4 bits, and it can store an index of array 0 to 0xF.
Unsigned long long variable consists of 64 bits, and it can store 16 nibbles: 64/4=16.
Insertion can be described as below.  

    mask = ~(unsigned long long)0 << (pos *= DIGIT_WIDTH);
    index = ((index & mask) << DIGIT_WIDTH)     // make a gap
          | (idx << pos)                        // insert idx
          | (index & ~mask);                    // remained part
Where **idx** is an index of an input array,
and **pos** is a positon to insert.
pos is changed from nibble position to bit position in the first statement.
**DIGIT_WIDTH** is bit width 4.  
The following code reorder pointers of array if nmemb <= 16.  

    for (size_t i = 0; i < nmemb; index >>= DIGIT_WIDTH)
        store[i++] = load[index & MASK_DIGIT];
Where **load** is an input array of pointers,
and **store** is an output array of pointers.
Time complexity to insert is *O*(*n*).
Therefore, time complexity of nibble insertion sort with binary search is *O*(*n*log(*n*)).

Insertion sort can be used with merge sort.
There is 3 types of insertion sort.  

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
Comparisons by binary search is the less than by scanning.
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