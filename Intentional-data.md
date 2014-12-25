Random choice of pivot prevent from most bad cases. N=10000  

[Sorted data](https://github.com/leorge/qmisort/blob/master/sorted.awk) : 0, 1, 2, ..., 9998, 9999  

    qsort(3)        usec = 2056    call = 0     compare = 64608     copy = 0
    qsort_head()    usec = 681743  call = 9999  compare = 50004999  copy = 9999
    qsort_tail()    usec = 719409  call = 9999  compare = 49995000  copy = 19998
    qsort_random()  usec = 2465    call = 5881  compare = 129430    copy = 21762
qsort(3) : merge sort in GNU C library.  
[qsort_head()](https://github.com/leorge/qmisort/blob/master/qsort_head.c) : Pivot is a first element.  
[qsort_tail()](https://github.com/leorge/qmisort/blob/master/qsort_tail.pl) : Pivot is a last element.  
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c) : Pivot is chosen at random or middle.  

[Data for middle pivot](https://github.com/leorge/qmisort/blob/master/middle.pl) :
2, 5002, 4, 7502, 6, 5004, ..., 4998, 7500, 5000, 9376, 1, 3, 5, 7, ... , 9995, 9997, 9999  

    qsort(3)        usec = 2644    call = 0     compare = 95808     copy = 0
    qsort_middle()  usec = 733059  call = 9999  compare = 50024997  copy = 39996
    qsort_random()  usec = 7503    call = 6665  compare = 371532    copy = 54296
[qsort_middle()](https://github.com/leorge/qmisort/blob/master/qsort_middle.c) :
Pivot is a middle element.

[Median-of-3 killer](https://github.com/leorge/qmisort/blob/master/median3.awk) :
9999, 0, 1, 2, ..., 9997, 9998  

    qsort(3)        usec = 4493    call = 0     compare = 74594     copy = 0
    qsort_trad()    usec = 693595  call = 9999  compare = 50054994  copy = 39996
    qsort_random()  usec = 2099    call = 6667  compare = 123813    copy = 28821
[qsort_trad()](https://github.com/leorge/qmisort/blob/master/qsort_trad.c) :
Pivot is median of first, middle and last elements.  

[Valley pattern](https://github.com/leorge/qmisort/blob/master/valley.awk) :
9999, 9997, 9995, ..., 5, 3, 1, 0, 2, 4, 6, ..., 9994, 9996, 9998  

    qsort(3)        usec = 2170   call = 0      compare = 71807   copy = 0
    qsort_head()    usec = 10009  call = 9999	compare = 527145  copy = 99537
    qsort_middle()  usec = 17918  call = 9999	compare = 981276  copy = 93165
    qsort_trad()    usec = 8679   call = 9999	compare = 425702  copy = 105273
    qsort_tail()    usec = 7496   call = 6649	compare = 403154  copy = 67196
    qsort_random()  usec = 18410  call = 5985	compare = 943200  copy = 63326
This is a bad case for most of quicksort.
And qsort_random() is the slowest.  

***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)
for few data such as same, zigzag etc  
[Next] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)