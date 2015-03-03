Random choice of pivot prevent from most bad cases.

[Sorted data](https://github.com/leorge/qmisort/blob/master/sorted.awk) : 0, 1, 2, ..., 9998, 9999  

    $ N=10000; seq -w 1 $N | Debug/Sort -N $N -flrV 1
    arguments : -N 10000 -flrV 1
    qsort(3)       usec = 2667   call = 0    compare = 64608    copy = 0
    qsort_first()  usec = 817784 call = 9999 compare = 50014998 copy = 0
    qsort_hole()   usec = 647141 call = 9999 compare = 49995000 copy = 19998
    qsort_random() usec = 2674   call = 5801 compare = 129444   copy = 21601
qsort(3) : GNU C library.  
[qsort_first()](https://github.com/leorge/qmisort/blob/master/qsort_first.c) : Pivot is a first element.  
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.pl) : Pivot is a last element.  
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c) : Pivot is chosen at random or middle.  

[Data for middle pivot](https://github.com/leorge/qmisort/blob/master/middle.pl) :
2, 5002, 4, 7502, 6, 5004, ..., 4998, 7500, 5000, 9376, 1, 3, 5, 7, ... , 9995, 9997, 9999  

    $ N=10000; src/middle.pl $N | Debug/Sort -N $N -drV 1
    arguments : -N 10000 -drV 1
    qsort(3)       usec = 3372   call = 0    compare = 95808    copy = 0
    qsort_middle() usec = 784048 call = 9999 compare = 49995000 copy = 29997
    qsort_random() usec = 3316   call = 6649 compare = 172283   copy = 54015
[qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Pivot is a middle element.

[Median-of-3 killer](https://github.com/leorge/qmisort/blob/master/median3.awk) :
9999, 0, 1, 2, ..., 9997, 9998  

    $ N=10000; src/median3.awk $N | Debug/Sort -N $N -3rV 1
    arguments : -N 10000 -3rV 1
    qsort(3)       usec = 2328   call = 0    compare = 74594    copy = 0
    qsort_med3()   usec = 370688 call = 5000 compare = 25020001 copy = 29997
    qsort_random() usec = 2990   call = 6666 compare = 126237   copy = 29198
[qsort_med3()](https://github.com/leorge/qmisort/blob/master/qsort_med3.c) :
Pivot is median of first, middle and last elements.  

[Valley pattern](https://github.com/leorge/qmisort/blob/master/valley.awk) :
9999, 9997, 9995, ..., 5, 3, 1, 0, 2, 4, 6, ..., 9994, 9996, 9998  

    $ N=10000; src/valley.awk $N | Debug/Sort -N $N -fd3lrV 1
    arguments : -N 10000 -fd3lrV 1
    qsort(3)       usec = 1603   call = 0    compare = 71807    copy = 0
    qsort_first()  usec = 7226   call = 6720 compare = 380894   copy = 93984
    qsort_middle() usec = 520840 call = 6667 compare = 25028318 copy = 12534996
    qsort_med3()   usec = 7272   call = 5679 compare = 350823   copy = 105936
    qsort_hole()   usec = 6886   call = 6649 compare = 403154   copy = 67196
    qsort_random() usec = 9236   call = 6013 compare = 519763   copy = 62572
This is a bad case for most of quicksort algorithm.
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Time complexity](https://github.com/leorge/qmisort/wiki/Time-complexity)  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
