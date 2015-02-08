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
The following table is accurate elapsed time in various size and N.

    $ src/evaluate.sh 10 20 -Gknb | src/evaluate.awk
    size=16       12   13   14   15    16    17     18     19     20
    qsort         739  1597 3420 7427  16020 32698  72154  149078 316831
    merge_pointer 596  1302 2836 6248  13809 29179  62619  140779 325114
    mi_psort      546  1202 2610 5739  12837 27308  59243  133746 310300
    mi_pnibble    572  1239 2720 5983  12824 27970  60784  137625 319746
    mi_pbin       571  1256 2734 6088  12836 28224  61371  138562 319088
    
    size=32       12   13   14   15    16    17     18     19     20
    qsort         810  1740 3758 8299  17798 39224  83160  177418 386337
    merge_pointer 583  1280 2814 6099  13616 30968  68206  158072 361071
    mi_psort      541  1195 2617 5775  12793 29104  64438  151290 345679
    mi_pnibble    561  1238 2691 5898  13113 29943  66440  155248 356734
    mi_pbin       568  1254 2756 6110  13447 30127  66594  154725 356008
    
    size=64       12   13   14   15    16    17     18     19     20
    qsort         690  1535 3342 7806  16710 38077  98642  228174 524444
    merge_pointer 599  1330 2930 6544  14427 32586  77364  179564 412051
    mi_psort      559  1248 2728 6137  13526 30580  74180  173093 395692
    mi_pnibble    575  1277 2806 6301  13850 31669  75943  178052 408242
    mi_pbin       584  1296 2860 6408  14043 31701  76949  177369 406490
    
    size=128      12   13   14   15    16    17     18     19     20
    qsort         754  1640 3794 8284  18968 49566  119614 270104 602906
    merge_pointer 632  1398 3120 6793  15139 36235  85472  195765 445267
    mi_psort      585  1310 2930 6406  14302 34671  82393  189622 429719
    mi_pnibble    601  1339 2990 6553  14656 35727  84412  193813 440671
    mi_pbin       609  1362 3023 6677  14732 36171  84276  193089 438463
    
    size=256      12   13   14   15    16    17     18     19     20
    qsort         854  1962 4422 10406 26792 65034  148320 329663 735414
    merge_pointer 679  1539 3380 7535  18217 42543  97926  220349 494337
    mi_psort      625  1424 3094 6990  16819 39936  92910  209847 473611
    mi_pnibble    641  1447 3211 7092  17222 40782  94316  213105 481508
    mi_pbin       648  1461 3204 7171  17334 40754  94867  215346 482334
    
    size=512      12   13   14   15    16    17     18     19     20
    qsort         1047 2359 5702 14421 33931 77751  171952 379475 821036
    merge_pointer 727  1592 3637 8575  20641 46691  106499 242873 539920
    mi_psort      670  1477 3363 8235  19525 45851  103084 234722 522806
    mi_pnibble    687  1506 3425 8349  19793 45856  104586 236958 529585
    mi_pbin       690  1512 3450 8452  19857 46254  105158 238734 532549
    
    size=1024     12   13   14   15    16    17     18     19     20
    qsort         1318 3473 8764 20178 45809 100154 216559 471208 998704
    merge_pointer 745  1761 4333 10296 23680 54325  122133 273286 598395
    mi_psort      693  1609 3998 9558  22030 50619  114980 256215 571786
    mi_pnibble    708  1622 4044 9576  22259 51083  116024 259131 578706
    mi_pbin       710  1645 4092 9698  22517 51706  117223 262461 579636
All of **MI**(Merge and Insertion) sort is faster than merge sort.
**Conventional insertion sort is the fastest**.
Binary search is slower than scan.  
The following graph is in the case of 64 bytes/elements.
![merge_insert](https://cloud.githubusercontent.com/assets/9203919/6097782/69ae2b8c-b00d-11e4-9323-2fe6738af95d.png)
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Merge sort](https://github.com/leorge/qmisort/wiki/Merge-sort)  
[Next] : [Hybrid sorting](https://github.com/leorge/qmisort/wiki/Hybrid-sorting)