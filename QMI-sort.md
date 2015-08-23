[**Rewriting now**]  
It is said that
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort)
is relatively efficient for small array,
and often is used as a part of hybrid sorting.  

    $ N=64; src/random.awk $N | Debug/Sort -N $N -P mqibLhHBCup -V 1
    arguments : -N 64 -P mqibLhHBCup -V 1
    qsort(3)         usec = 53  call = 0   compare = 299  copy = 0
    merge_pointer(*) usec = 77  call = 63  compare = 299  copy = 66
    qsort_phole(*)   usec = 66  call = 44  compare = 370  copy = 67
    insert_sort(*)   usec = 90  call = 63  compare = 1087 copy = 66
    insert_binary(*) usec = 53  call = 63  compare = 266  copy = 67
    shellsort(*)     usec = 66  call = 245 compare = 514  copy = 67
    heap_sort(*)     usec = 75  call = 127 compare = 589  copy = 68
    heap2_sort(*)    usec = 57  call = 96  compare = 583  copy = 66
    bubble_sort(*)   usec = 196 call = 53  compare = 1895 copy = 66
    comb_sort(*)     usec = 72  call = 25  compare = 1085 copy = 67
    stepup_sort(*)   usec = 57  call = 48  compare = 1896 copy = 66
    step_sort(*)     usec = 40  call = 36  compare = 1440 copy = 66

    $ src/psort.sh `seq 4 24`
![psort24](https://github.com/leorge/qmisort/wiki/images/psort24.png)  
[data](https://github.com/leorge/qmisort/wiki/text/psort24)  

    $ l=6; N=`echo $l*1024 | bc`; src/random.awk $N |
    > Debug/Sort -N $N -P M -l $l -y i -V 2 |
    > grep 'start.*insert' | wc
       1024   14336   88064
![merge_hybrid](https://github.com/leorge/qmisort/wiki/images/merge_hybrid.png)  
[data](https://github.com/leorge/qmisort/wiki/text/merge_hybrid)  
![QMI16](https://github.com/leorge/qmisort/wiki/images/qmi16.png)  
[data](https://github.com/leorge/qmisort/wiki/text/qmi16)  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  
