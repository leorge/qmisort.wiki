[**Editing now**]  
There is 2 way to find a location to insert element.
Scan can make
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm)
to be stable.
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
Time complexity of reordering is *O*(*n*).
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
The following list is accurate elapsed time in various size and N.

    size=16       12   13   14   15    16    17     18     19     20
    qsort         695  1562 3390 7378  15278 32909  69755  150680 313985
    merge_pointer 577  1305 2729 5960  13151 28709  62580  141621 322082
    mi_psort      531  1203 2552 5583  12289 27165  59112  133839 306368
    mi_pnibble    548  1237 2620 5767  12604 27992  60954  138684 315704
    mi_pbin       557  1258 2661 5839  12797 28317  61612  138761 315700
    
    size=32       12   13   14   15    16    17     18     19     20
    qsort         825  1783 3890 8323  17897 39552  82564  178963 389639
    merge_pointer 608  1335 2801 6282  13812 31372  67747  158414 363510
    mi_psort      554  1228 2619 5770  12935 29037  64679  150884 347763
    mi_pnibble    573  1269 2695 5943  13305 30161  66386  156768 359909
    mi_pbin       583  1280 2736 6029  13451 30147  66809  156860 359185
    
    size=64       12   13   14   15    16    17     18     19     20
    qsort         696  1570 3436 7787  16743 38220  98965  233730 523709
    merge_pointer 601  1377 2916 6727  14352 32164  78476  184574 409370
    mi_psort      558  1272 2726 6115  13428 30376  74160  176161 393562
    mi_pnibble    575  1312 2807 6358  13771 31371  75911  178843 406445
    mi_pbin       583  1324 2838 6359  13984 31481  75796  176411 404139
    
    size=128      12   13   14   15    16    17     18     19     20
    qsort         753  1612 3715 8425  18948 50569  118700 271444 599600
    merge_pointer 632  1396 3125 6858  15132 36563  85549  196644 442745
    mi_psort      585  1304 2934 6474  14284 34478  82237  188518 427696
    mi_pnibble    601  1336 3026 6625  14598 35352  84196  193506 436777
    mi_pbin       608  1350 3011 6674  14798 35376  83993  192222 436185
    
    size=256      12   13   14   15    16    17     18     19     20
    qsort         886  2008 4448 10376 26617 65280  149178 327905 727455
    merge_pointer 711  1595 3383 7542  18046 42450  97418  218173 494227
    mi_psort      638  1440 3134 6950  16882 39883  92261  209165 473291
    mi_pnibble    659  1489 3189 7087  17189 40522  93878  213631 482468
    mi_pbin       671  1515 3208 7151  17311 40909  93263  214113 482194
    
    size=512      12   13   14   15    16    17     18     19     20
    qsort         1049 2348 5811 14471 34022 78897  172806 376826 818905
    merge_pointer 756  1591 3631 9005  20613 47097  107016 241763 538827
    mi_psort      680  1468 3399 8385  19680 45590  103540 233775 524409
    mi_pnibble    701  1503 3436 8691  19921 45800  104385 236256 530758
    mi_pbin       706  1513 3512 8577  19942 46525  105608 238112 535329
    
    size=1024     12   13   14   15    16    17     18     19     20
    qsort         1362 3489 8682 20060 45876 100435 216175 465116 998096
    merge_pointer 771  1819 4335 10138 23688 54290  122232 270730 599820
    mi_psort      703  1618 4005 9416  22419 50971  114564 257462 571466
    mi_pnibble    706  1666 4015 9516  22369 51713  116050 259646 577201
    mi_pbin       711  1680 4099 9700  22520 52166  116447 260984 581767
All of **MI**(Merge and Insertion) sort is faster than merge sort.
**Conventional insertion sort is the fastest**.
Binary search is slower than scan.  
The following graph is in the case of 64 bytes/elements.
![merge_insert](https://cloud.githubusercontent.com/assets/9203919/6097782/69ae2b8c-b00d-11e4-9323-2fe6738af95d.png)
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Merge sort](https://github.com/leorge/qmisort/wiki/Merge-sort)  
[Next] : [Hybrid sorting](https://github.com/leorge/qmisort/wiki/Hybrid-sorting)