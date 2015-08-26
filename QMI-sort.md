[**Rewriting now**]  
It is said that
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort)
is relatively efficient for small data set,
and used as a part of
[hybrid algorithm](https://en.wikipedia.org/wiki/Hybrid_algorithm).
Verification is necessary
because time complexity of insertion sort is *O*(*n*^2) in average-case.
At first, compare comparisons in varous algorithms.

    $ N=24; src/random.awk $N | Debug/Sort -N $N -P mqibLhHBCup -V 1
    arguments : -N 24 -P mqibLhHBCup -V 1
    qsort(3)         usec = 8  call = 0  compare = 83  copy = 0
    merge_pointer(*) usec = 21 call = 23 compare = 83  copy = 27
    qsort_phole(*)   usec = 10 call = 16 compare = 95  copy = 26
    insert_sort(*)   usec = 10 call = 23 compare = 177 copy = 27
    insert_binary(*) usec = 9  call = 23 compare = 72  copy = 25
    shellsort(*)     usec = 10 call = 85 compare = 131 copy = 25
    heap_sort(*)     usec = 10 call = 47 compare = 147 copy = 25
    heap2_sort(*)    usec = 9  call = 36 compare = 147 copy = 24
    bubble_sort(*)   usec = 10 call = 19 compare = 246 copy = 27
    comb_sort(*)     usec = 12 call = 17 compare = 257 copy = 25
    stepup_sort(*)   usec = 13 call = 21 compare = 269 copy = 26
    step_sort(*)     usec = 11 call = 16 compare = 221 copy = 27
-P : Indirect sorting. Thus, copies are near to N. Parameters are below.  
m : merge sort.  
q : quicksort.  
i : insertion sort with linear search.  
b : insertion sort with binary search.  
L : [shell sort](https://en.wikipedia.org/wiki/Shell_sort).
Gap list of is
[fibonacci sequence](https://en.wikipedia.org/wiki/Fibonacci_number).  
h : [heap sort](https://en.wikipedia.org/wiki/Heapsort)
that builds up a heap tree from the second element.  
H : heap sort that builds up a heap tree from the farthest node from root.  
B : [bubble sort](https://en.wikipedia.org/wiki/Bubble_sort).  
C : Comb sort  
u : stepup_sort is a variation of bubble sort,
may be already published in another name.
Loop structure is same to bubble sort.
When a larger element is found,
key element and a element before the found element are exchanged,
then a key is stepped up to the found element.
Unstable.  
p: Bi-directional stepup_sort like 
[cocktail sort](https://en.wikipedia.org/wiki/Cocktail_sort).  

Comparisons are classified in 3 groups.
Merge sort, quick sort and binary insertion sort is the Least Comparisons Group.
Bubble sort and variations are the Largest Comparisons Group.  
However, this is one-shot data.
The following chart exhibits comparisons in various N.
Every point is average of 10 random data.

![psort](https://github.com/leorge/qmisort/wiki/images/psort.png)  
[data](https://github.com/leorge/qmisort/wiki/text/psort)  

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