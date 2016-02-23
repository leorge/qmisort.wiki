[**Writing now**]  
If N is large, both qsort_first() and quick_hole() encounters stack-overflow in the case of sorted data.  

    $ src/sorted.awk 12 | xargs echo   # sample of sorted data
    00 01 02 03 04 05 06 07 08 09 10 11
    $ src/sorted.awk 100000 > data
    $ for N in `seq 40000 10000 100000`; do Debug/Sort -N $N -fhV 1 data; done
    arguments : -N 40000 -fhV 1 data
    qsort(3)      usec = 8776     call = 0     compare = 298432     copy = 0
    qsort_first() usec = 13581996 call = 39999 compare = 800059998  copy = 0
    quick_hole()  usec = 11062354 call = 39999 compare = 799980000  copy = 79998
    arguments : -N 50000 -fhV 1 data
    qsort(3)      usec = 9799     call = 0     compare = 382512     copy = 0
    qsort_first() usec = 21149308 call = 49999 compare = 1250074998 copy = 0
    Segmentation fault (core dumped)
    arguments : -N 60000 -fhV 1 data
    qsort(3)      usec = 11746    call = 0     compare = 469008     copy = 0
    qsort_first() usec = 30380979 call = 59999 compare = 1800089998 copy = 0
    Segmentation fault (core dumped)
    arguments : -N 70000 -fhV 1 data
    qsort(3)      usec = 15002    call = 0     compare = 555200     copy = 0
    qsort_first() usec = 41633101 call = 69999 compare = 2450104998 copy = 0
    Segmentation fault (core dumped)
    arguments : -N 80000 -fhV 1 data
    qsort(3)      usec = 15597    call = 0     compare = 636864     copy = 0
    qsort_first() usec = 53678405 call = 79999 compare = 3200119998 copy = 0
    Segmentation fault (core dumped)
    arguments : -N 90000 -fhV 1 data
    qsort(3)      usec = 19712    call = 0     compare = 723680     copy = 0
    Segmentation fault (core dumped)
    arguments : -N 100000 -fhV 1 data
    qsort(3)      usec = 19864    call = 0     compare = 815024     copy = 0
    Segmentation fault (core dumped)
> [sorted.awk](https://github.com/leorge/qmisort/blob/master/sorted.awk) : 
Print a sequence of numbers [0, N).  

The number of calls is N-1 as above
because the largest element is chosen as a pivot,
thus N is decreased by one in every recursive call while N\>1.
Parameters are passed via stack area to a function.
Thus too deep recursive call exceeds the limit of stack size.  
However, it is possible to prevent from stack-overflow as below.  

    $ N=100000; src/sorted.awk $N | Debug/Sort -N $N -SV 1
    arguments : -N 100000 -SV 1 data
    qsort(3)       usec = 20815    call = 0     compare = 815024     copy = 0
    quick_secure() usec = 69800280 call = 99999 compare = 4999950000 copy = 199998
> quick_secure() : Secure version of quick_hole() called by **-S** option.

The difference between quick_hole() and quick_secure() is small.  
[**coffee time now**]  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Pivot hole](https://github.com/leorge/qmisort/wiki/Pivot-hole)  
[Next] : [Asymmetric loops](https://github.com/leorge/qmisort/wiki/Asymmetric-loops)  
