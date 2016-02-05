[**Writing now**]  
It is possible to make Quicksort secure as below.

    $ N=100000; src/sorted.awk $N > data
    $ for a in S h; do Debug/Sort -N $N -$a -V 1 data; done
    arguments : -N 100000 -S -V 1 data
    qsort(3)       usec = 20815    call = 0     compare = 815024     copy = 0
    quick_secure() usec = 69800280 call = 99999 compare = 4999950000 copy = 199998
    arguments : -N 100000 -h -V 1 data
    qsort(3)       usec = 19971    call = 0     compare = 815024     copy = 0
    Segmentation fault (core dumped)
    $
> quick_secure() : secure version of quick_hole() called by **-S** option.

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)  

