[**Writing now**]  
If N is large, quick_hole() encounters stack overflow in the case of sorted data.  

    $ src/sorted.awk 12 | xargs echo   # sample of sorted data
    00 01 02 03 04 05 06 07 08 09 10 11
    $ N=50000; src/sorted.awk $N > data
    $ for N in 30000 40000 50000; do Debug/Sort -N $N -hV 1 data; done
    arguments : -N 30000 -hV 1 data
    qsort(3)     usec = 7900      call = 0     compare = 219504    copy = 0
    quick_hole() usec = 6581317   call = 29999 compare = 449985000 copy = 59998
    arguments : -N 40000 -hV 1 data
    qsort(3)     usec = 7786      call = 0     compare = 298432    copy = 0
    quick_hole() usec = 11566259  call = 39999 compare = 799980000 copy = 79998
    arguments : -N 50000 -hV 1 data
    qsort(3)     usec = 11468     call = 0     compare = 382512    copy = 0
    Segmentation fault (core dumped)
> [sorted.awk](https://github.com/leorge/qmisort/blob/master/sorted.awk) : 
print a sequence of numbers [0, N).  

The number of calls is N-1 as above
because the largest element is chosen as a pivot,
thus N is decreased by one in every recursive call while N\>1.
Parameters are passed via stack area to a function.
Thus too deep recursive call exceeds the limit of stack size.  
However, it is possible to prevent from stack-overflow.  

    $ N=100000; src/sorted.awk $N | Debug/Sort -N $N -SV 1
    arguments : -N 100000 -SV 1 data
    qsort(3)       usec = 20815    call = 0     compare = 815024     copy = 0
    quick_secure() usec = 69800280 call = 99999 compare = 4999950000 copy = 199998
> quick_secure() : secure version of quick_hole() called by **-S** option.

The difference between quick_hole() and quick_secure() is small.  
[**coffee time now**]  
The stack overflow does not occur even if quick_hole() input malicious data.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)  

