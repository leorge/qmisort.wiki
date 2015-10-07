[**Rewriting now**]  
The number of comparisons in merge sort for random data is
only 2% less than that for the worst data.
And, the time complexity is not a problem if N is small.
Therefore, another algorithm may be better for small data set.
There is a need to examine several algorithms.  
In this project,
merge sort in hybrid sort is indirect sort,
thus sorting functions for small data set are compared as a pointer sort.

    $ N=24; src/random.awk $N | Debug/Sort -N $N -I mqibLhHBCup -V 1
    arguments : -N 24 -I mqibLhHBCup -V 1
    qsort(3)         usec = 11  call = 0   compare = 82  copy = 0
    merge_pointer(*) usec = 114 call = 23  compare = 82  copy = 24
    qsort_pointer(*) usec = 17  call = 15  compare = 79  copy = 25
    insert_linear(*) usec = 15  call = 23  compare = 178 copy = 24
    insert_binary(*) usec = 13  call = 23  compare = 71  copy = 24
    shellsort(*)     usec = 12  call = 101 compare = 128 copy = 24
    heap_top(*)      usec = 14  call = 47  compare = 145 copy = 23
    heap_bottom(*)   usec = 12  call = 36  compare = 141 copy = 23
    bubble_sort(*)   usec = 29  call = 23  compare = 276 copy = 24
    comb_sort(*)     usec = 15  call = 15  compare = 236 copy = 23
    stepup_sort(*)   usec = 16  call = 21  compare = 259 copy = 23
    step_sort(*)     usec = 14  call = 16  compare = 218 copy = 23
> -I : Indirect sort. Thus, copies are near to N.
call is loops corresponds to recursive calls.  
merge_pointer : merge sort called by **-I m** option.  
quick_phole : quicksort called by **-I q** option.  
insert_linear : 
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort)
with linear search called by **-I i** option.  
insert_binary : insertion sort with binary search called by **-I b** option.  
shellsort : [shell sort](https://en.wikipedia.org/wiki/Shell_sort) called by **-I L** option.
Gap list is
[fibonacci sequence](https://en.wikipedia.org/wiki/Fibonacci_number).  
heap_top : [heap sort](https://en.wikipedia.org/wiki/Heapsort) called by **-I h** option.
Initial heap is built up by top-down.  
heap_bottom : heap sort called by **-I H** option.
Initial heap is built up by bottom-up.  
bubble_sort : [bubble sort](https://en.wikipedia.org/wiki/Bubble_sort) called by **-I B** option.  
comb_sort : [Comb sort](https://en.wikipedia.org/wiki/Comb_sort) called by **-I C** option.  
stepup_sort : variation of bubble sort called by **-I u** option.
Loop structure is same to bubble sort.
Swaps are reduced;
key element and a element before the found element are exchanged,
then a key value is stepped up to the found element.
Unstable.
May be already published in another name.  
step_sort: Bi-directional stepup sort Called by **-I p** option.
The number of calls and comparisons are reduced.  

Comparisons are classified in 3 groups.
Merge sort, quick sort and binary insertion sort are the Least Comparisons Group.
Bubble sort and variations are the Largest Comparisons Group.
However, this is one-shot data.
The following chart exhibits comparisons in various N.
Bubble_sort() and stepup_sort() are omitted.

![psort](https://github.com/leorge/qmisort/wiki/images/psort.png)  
>[data](https://github.com/leorge/qmisort/wiki/text/psort)
includes bubble_sort() and stepup_sort().  

Step sort is better than com sort.
Linear insertion sort is on the same level with 2 heap sorts.
Binary insertion sort is the best.

The following chart exhibits performance of indirect hybrid merge sort with various pointer sorting algorithms,
because it is difficult to sum up short processing times exactly.
If N=*k*\*2^n,
where *k* is a small boundary to change pointer sort,
merge sort divides array to *k* elements and calls pointer sorts 2^n times.
For example, *k*=6 and 2^n=1024 in the following command. 

    $ k=6; N=`echo $k*1024 | bc`; src/random.awk $N |
    > Debug/Sort -N $N -I M -l $k -y i -V 2 |
    > grep 'start.*insert' | tee tmp$$ | wc; head -3 tmp$$
       1024   14336   88064
    insert_linear() start in ../src/insert_sort.c nmemb = 6 : 4486 2761 4388 1938 3642 2936
    insert_linear() start in ../src/insert_sort.c nmemb = 6 : 1229 1730 0984 5918 3245 4927
    insert_linear() start in ../src/insert_sort.c nmemb = 6 : 4000 3356 3654 3450 4635 5722
wc : linux command to print newline, word, and byte counts for each file

tmp$$ is 1024 lines, therefore insert_linear() is called 1024 times.
N for insert_linear() are 6.

Y axis in the following chart is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of merge is 1 at small boundary is 20.  
![merge_hybrid](https://github.com/leorge/qmisort/wiki/images/merge_hybrid.png)  
Raw data and result is [here](https://github.com/leorge/qmisort/wiki/text/merge_hybrid).
Elapsed time includes processing time of merge sort,
and excludes indexing time and reordering time by cyclic permutation.  

The performance does not depend on the comparisons.
Shell sort and 2 heap sorts are in the worst performance group.
Binary insertion sort and bubble sorts are in the middle perfomance group.
And linear insertion sort is the best performance,
especially N<=13.  

The performance of merge is almost entire merge sort.
Therefore, hybrid sort of merge sort and linear insertion sort is better if N is not small,
and hybrid sort of quicksort and merge sort and linear insertion sort is the best algorithm.
I named this **QMI sort** and determined that small boundary is 13,
because if merge sort divide partition,
least N of insertion sort is 7.

The following chart exhibits performance of QMI sort.
Y axis is normalized **elapsed time / *n*log(*n*)**
where elapsed time of qsort_hole() at N=2^20=1M is 1.

![QMI16](https://github.com/leorge/qmisort/wiki/images/qmi16.png)  
![QMI256](https://github.com/leorge/qmisort/wiki/images/qmi256.png)  
qsort : qsort(3) of GNU library. merge sort.  
qsort_hole : prototype of quicksort using a hole.  
qsort_random3 : secure qsort_hole.
pivot is median of 3 random elements.  
qsort_hybrid : QMI sort.  
merge_phybrid : Indirect hybrid merge sort.  
[Command and result](https://github.com/leorge/qmisort/wiki/text/qmi).  

QMI sort is the fastest in practical element size.

Parallelization is the next step,
however C language doesn't support it,
and it depends on library or lower level.
Thus, here is the goal of this project.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Threshold](https://github.com/leorge/qmisort/wiki/Threshold)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  