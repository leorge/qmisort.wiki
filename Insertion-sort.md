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
[insert_sort()](https://github.com/leorge/qmisort/blob/master/insert_sort.c)
: Insertion sort  
However, it is said that insertion sort is relatively efficient for small array,
and often is used as part of hybrid sorting.  

There is 2 way to find a location to insert element.
Scanning can make insertion sort to be stable.
However, time complexity is
[quadratic](https://en.wikipedia.org/wiki/Insertion_sort#Best.2C_worst.2C_and_average_cases).
Time complexity of search can be reduced to *O*(*n* log*n*) by binary search
ignoring stability.
However, time complexity of insertion is still quadratic.  
I have devised **nibble insertion sort** to resolve complexity of insertion when N <= 16.
A nibble is 4 bits, and it can store an index 0 up to 0xF.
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
The following code reorder pointers of array.  

    for (size_t i = 0; i < nmemb; index >>= DIGIT_WIDTH)
        store[i++] = load[index & MASK_DIGIT];
Time complexity of insertion and reordering is *O*(*n*).
Thus, time complexity of nibble insertion sort with binary search is *O*(*n* log*n*).
However, **complexity is invalid because N is limited**.  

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
: hybrid sorting of merge sort and insersion sort with binary search.  
[mi_pnblbin(\*)](https://github.com/leorge/qmisort/blob/master/merge_nblbin.c)
: hybrid sorting of merge sort and nibble insertion sort with binary search.  
Comparisons by binary search is the less than by scanning.
Elapsed time (usec =) is unreliable.  

Sorted data in reverse order is a worst case for insertion sort.  

    $ N=100000; seq -w $N -1 1 | Debug/Sort -N $N -GkbnKV 1 | tee tmp$$
    arguments : -N 100000 -GkbnKV 1
    qsort(3)         usec = 20463 call = 0     compare = 853904  copy = 0
    merge_pointer(*) usec = 15435 call = 99999 compare = 853904  copy = 150000
    mi_psort(*)      usec = 20301 call = 16383 compare = 1213232 copy = 150000
    mi_pnibble(*)    usec = 21730 call = 16383 compare = 1213232 copy = 150000
    mi_pbin(*)       usec = 17834 call = 16383 compare = 862096  copy = 150000
    mi_pnblbin(*)    usec = 16247 call = 16383 compare = 862096  copy = 150000
Performance is better than the random data.

The following chart is accurate elapsed time in 2 size and N.  

    $ src/evaluate.sh 6 20 -GkbnK | src/evaluate.awk
    size=16       12  13   14   15   16    17    18    19     20
    qsort         726 1530 3387 7072 15152 33650 71254 150028 316272
    merge_pointer 569 1260 2844 5978 13093 29221 62748 140981 321789
    mi_psort      540 1187 2680 5715 12654 27886 60361 135429 313208
    mi_pnibble    550 1201 2706 5722 12576 28481 60951 137001 318132
    mi_pbin       580 1279 2867 6110 13166 29666 64159 143706 331031
    mi_pnblbin    549 1209 2719 5823 12691 28129 60964 135746 314421
![insert16](https://github.com/leorge/qmisort/wiki/images/insert16.png)  

    size=64       12  13   14   15   16    17    18    19     20
    qsort         718 1570 3327 7840 16521 38555 97349 229862 532583
    merge_pointer 600 1324 2925 6484 14316 32505 79108 180034 418983
    mi_psort      566 1253 2764 6201 13782 31008 76342 175656 400432
    mi_pnibble    577 1276 2828 6296 13936 31538 75909 179376 408496
    mi_pbin       608 1345 2962 6697 14586 33103 79661 185514 420340
    mi_pnblbin    579 1285 2837 6298 14100 31562 77329 176894 402177
![insert64](https://github.com/leorge/qmisort/wiki/images/insert64.png)  
[All of data in text](https://github.com/leorge/qmisort/wiki/text/insertion)  
**mi_psort** (conventional insertion sort) is the fastest.
Binary search and nibble insertion are slower than the simple algorithm.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  