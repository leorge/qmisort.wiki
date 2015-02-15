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
The following list is accurate elapsed time in various size and N.

    $ src/evaluate.sh 10 20 -Gknb | src/evaluate.awk | tee tmp$$
    size=16       12   13   14   15    16    17     18     19     20
    qsort         1059 1596 3394 7301  15563 33807  71927  150145 318922
    merge_pointer 572  1302 2844 5923  13060 29620  62429  140431 324151
    mi_psort      538  1220 2660 5707  12461 28179  60166  135352 314970
    mi_pnibble    546  1234 2714 5759  12630 28119  60670  137018 318247
    mi_pbin       578  1317 2831 6071  13314 29430  63909  143843 329341
    
    size=32       12   13   14   15    16    17     18     19     20
    qsort         823  1754 3852 8341  17932 38478  84391  180425 386168
    merge_pointer 586  1293 2943 6480  13656 29704  69283  160924 360281
    mi_psort      550  1218 2754 6083  13046 28684  66222  156256 352590
    mi_pnibble    560  1231 2793 6133  13260 28920  67044  158263 361192
    mi_pbin       591  1301 2940 6503  13873 30536  69664  164785 372826
    
    size=64       12   13   14   15    16    17     18     19     20
    qsort         696  1536 3444 7686  16967 39002  99334  234090 531921
    merge_pointer 604  1324 2926 6818  14292 32691  80686  179623 423873
    mi_psort      563  1259 2775 6423  13710 31267  77470  175170 405521
    mi_pnibble    577  1280 2839 6499  13928 31518  78664  178298 406886
    mi_pbin       611  1344 2975 6745  14620 32937  82342  185259 429038
    
    size=128      12   13   14   15    16    17     18     19     20
    qsort         751  1689 3786 8301  18950 50391  120162 270951 599541
    merge_pointer 631  1436 3123 6828  15080 37613  85853  197798 443560
    mi_psort      587  1364 2943 6516  14594 35777  83066  191077 435010
    mi_pnibble    599  1380 2990 6614  14678 36342  84379  193897 440728
    mi_pbin       635  1445 3128 6998  15312 37451  87604  200450 455756
    
    size=256      12   13   14   15    16    17     18     19     20
    qsort         852  1993 4451 10327 26976 65048  149144 330553 727159
    merge_pointer 681  1586 3454 7491  17983 42454  97415  220821 494249
    mi_psort      629  1479 3240 7029  16945 40171  93212  211965 476269
    mi_pnibble    640  1486 3266 7044  17048 40548  94712  216223 479826
    mi_pbin       672  1561 3402 7416  17736 42105  97600  221755 492449
    
    size=512      12   13   14   15    16    17     18     19     20
    qsort         1033 2342 5696 14477 34385 79091  173288 377395 818894
    merge_pointer 752  1649 3620 8666  20442 47733  107230 240781 541029
    mi_psort      688  1552 3418 8328  19745 45221  104020 234914 527455
    mi_pnibble    701  1554 3413 8400  19882 46634  104066 236370 530820
    mi_pbin       737  1646 3929 9831  22322 51004  113547 260270 568873
    
    size=1024     12   13   14   15    16    17     18     19     20
    qsort         1336 3431 8715 20272 45586 100207 217373 467315 1016197
    merge_pointer 746  1764 4325 10263 23562 54533  121574 273074 601113
    mi_psort      696  1622 3939 9487  22205 50714  116626 260476 577954
    mi_pnibble    703  1638 4016 9535  22267 51206  116876 260331 579968
    mi_pbin       761  1862 4557 10837 24648 56628  126258 285462 621991
**mi_pbin** with binary search is slow.
Other **MI**(Merge and Insertion) sorts are faster than merge sort.
**mi_psort**,
conventional insertion sort,
is the fastest.
The following graph is in the case of 64 bytes/elements.
![merge_insert](https://cloud.githubusercontent.com/assets/9203919/6127662/e4abdd48-b170-11e4-8c04-e5c7c6cc942c.png)
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Merge sort](https://github.com/leorge/qmisort/wiki/Merge-sort)  
[Next] : [Hybrid sorting](https://github.com/leorge/qmisort/wiki/Hybrid-sorting)