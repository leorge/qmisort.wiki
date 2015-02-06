[**Editing now**]  
There is 2 way to find a location to insert element.
Scan can make
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm)
to be stable.
However, time complexity is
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
'idx' is index of array.
'pos' is a positon to insert,
and is changed from nibble position to bit position in the first statement.
'DIGIT_WIDTH' is bit width 4.
The following code is reordering.  

    for (size_t i = nmemb; i > 0; index >>= DIGIT_WIDTH) store[--i] = load[index & MASK_DIGIT];
Time complexity of reordering is *O*(*n*).
Thus, time complexity of nibble insertion sort with binary search is *O*(*n* log*n*).  
Insertion sort is used with merge sort.  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -kKV 1
    arguments : -N 10000 -GkKV 1
    qsort(3)         usec = 4201 call = 0    compare = 120529 copy = 0
    merge_pointer(*) usec = 3492 call = 9999 compare = 120529 copy = 10009
    mi_psort(*)      usec = 4698 call = 2047 compare = 127072 copy = 10009
    mi_pbin(*)       usec = 3430 call = 2047 compare = 120022 copy = 10009
Comparisons of qsort(3) and merge_pointer(\*) is the same.
merge_pointer(\*) is a simple merge sort.
mi_psort(\*) is hybrid sorting of merge sort and nibble insertion sort with scan.
mi_pbin(\*) use binary search like mi_psort.
Comparisons of mi_pbin(\*) is the least.
Elapsed time (usec =) is unreliable.  
The following table is a elapsed time in various size and N.

    $ src/evaluate.sh 10 20 -GkK | src/evaluate.awk | grep -v qsort
    size=16       12  13   14   15    16    17    18     19     20
    merge_pointer 560 1279 2772 5952  13318 28664 63269  140150 321842
    mi_psort      547 1240 2696 5787  12934 27981 62247  136973 318577
    mi_pbin       568 1299 2781 5956  13026 28769 63770  139640 322467
    
    size=32       12  13   14   15    16    17    18     19     20
    merge_pointer 575 1297 2862 6096  13419 29468 67005  155779 360909
    mi_psort      559 1268 2778 5939  13231 28992 66308  154958 358710
    mi_pbin       577 1301 2869 6169  13516 29742 67578  156400 359854
    
    size=64       12  13   14   15    16    17    18     19     20
    merge_pointer 592 1308 2869 6449  14480 32809 77512  178779 408378
    mi_psort      577 1276 2808 6373  14313 32998 75669  178491 409484
    mi_pbin       594 1315 2883 6532  14670 32989 77552  179322 410164
    
    size=128      12  13   14   15    16    17    18     19     20
    merge_pointer 615 1412 3044 6959  15089 35770 84473  194892 441389
    mi_psort      602 1376 2990 6829  14796 35564 84162  194731 441107
    mi_pbin       618 1406 3079 6926  15178 36234 85070  196410 444917
    
    size=256      12  13   14   15    16    17    18     19     20
    merge_pointer 694 1554 3430 7469  17972 42084 96708  218574 492725
    mi_psort      660 1494 3283 7105  17313 41184 94131  213141 479845
    mi_pbin       678 1524 3330 7271  17506 41561 95080  215823 484296
    
    size=512      12  13   14   15    16    17    18     19     20
    merge_pointer 713 1557 3592 8875  20441 48299 107341 239550 539669
    mi_psort      687 1502 3477 8470  19814 45932 105153 236532 531772
    mi_pbin       702 1539 3535 8649  20385 46517 106087 240365 539394
    
    size=1024     12  13   14   15    16    17    18     19     20
    merge_pointer 729 1756 4284 10134 23643 53428 120914 268249 602374
    mi_psort      707 1625 4015 9508  22373 51216 116084 259001 576723
    mi_pbin       721 1678 4103 9876  22808 52012 117845 263385 583357
mi_psort() is the fastest.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Merge sort](https://github.com/leorge/qmisort/wiki/Merge-sort)  
[Next] : Hybrid sorting