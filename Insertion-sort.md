[**Editing now**]  
Time complexity of
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm)
is *O*(*n*^2).  

    $ for N in 1000 2000 4000; do src/random.awk $N |
    > Debug/Sort -N $N -iV 1; done
    arguments : -N 1000 -iV 1
    qsort(3)      usec = 619   call = 0 compare = 8706    copy = 0
    insert_sort() usec = 6472  call = 1 compare = 255433  copy = 256438
    arguments : -N 2000 -iV 1
    qsort(3)      usec = 693   call = 0 compare = 19396   copy = 0
    insert_sort() usec = 23759 call = 1 compare = 1010607 copy = 1012612
    arguments : -N 4000 -iV 1
    qsort(3)      usec = 1371  call = 0 compare = 42782   copy = 0
    insert_sort() usec = 94126 call = 1 compare = 3999904 copy = 4003909
However, insertion sort is relatively efficient for small array,
and often is used as part of hybrid sorting.  
There is 2 way to find a location to insert element.
Scanning can make insertion sort to be stable.
However, time complexity of search is
[quadratic](https://en.wikipedia.org/wiki/Insertion_sort#Best.2C_worst.2C_and_average_cases).
Time complexity can be decreased to *O*(*n* log*n*) by binary search.
However, stability is lost
and time complexity of insertion is still quadratic.  
I have devised **nibble insertion sort** to resolve it when N <= 16.
Nibble is 4 bits, and it can store an index 0 to 0xF.
Unsigned long long can store 16 nibbles.
And, Insertion can be described in one statement as below.  

    mask = ~(unsigned long long)0 << (pos *= DIGIT_WIDTH);
    index = ((index & mask) << DIGIT_WIDTH)     // make a gap
          | (idx << pos)                        // insert idx
          | (index & ~mask);                    // remained part
'idx' is index of array to insert.
'pos' is a positon to insert,
and is changed from nibble position to bit position in the first statement.
'DIGIT_WIDTH' is bit width 4.
The following code is reordering pointers of array.  

    for (size_t i = nmemb; i > 0; index >>= DIGIT_WIDTH)
        store[--i] = load[index & MASK_DIGIT];
Time complexity of insertion and reordering is *O*(*n*).
Thus, time complexity of nibble insertion sort with binary search is *O*(*n* log*n*).
However, complexity is invalid because N is limited.  
Insertion sort is used with merge sort.
There is 3 types of insertion sort.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -GknbV 1
    arguments : -N 100000 -GknbV 1
    qsort(3)         usec = 54068 call = 0     compare = 1536525 copy = 0
    merge_pointer(*) usec = 47669 call = 99999 compare = 1536525 copy = 100011
    mi_psort(*)      usec = 50110 call = 16383 compare = 1639093 copy = 100011
    mi_pnibble(*)    usec = 48319 call = 16383 compare = 1639093 copy = 100011
    mi_pbin(*)       usec = 49755 call = 16383 compare = 1531705 copy = 100011
merge_pointer(\*) is a simple merge sort.
**mi_psort(\*)** is hybrid sorting of merge sort and conventional insertion sort.
**mi_pnibble(\*)** use nibble insertion sort with scan.
**mi_pbin(\*)** use nibble insertion sort with binary search.  
Comparisons of mi_pbin(\*) is the least.
Elapsed time (usec =) is unreliable.  
The following graph is accurate elapsed time in various size and N.  

![insert16](https://github.com/leorge/qmisort/wiki/images/insert16.png)  
![insert64](https://github.com/leorge/qmisort/wiki/images/insert64.png)  
[Data in text](https://github.com/leorge/qmisort/wiki/text/insertion)  
**mi_pbin**(binary search) is slow.
Other **MI**(Merge and Insertion) sorts are faster than merge sort.
**mi_psort**(conventional insertion sort) is the fastest.  
Simple algorithm may be better.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  
[Next] : 