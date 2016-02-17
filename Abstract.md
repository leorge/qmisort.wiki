I improved
[Quicksort](https://en.wikipedia.org/wiki/Quicksort)
[secure](https://github.com/leorge/qmisort/wiki/Secure-quicksort)
and faster in C language.  

[Pivot hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
reduces the number of copies about 1/3,
then the simplest new quicksort become faster than the linux library qsort(3).
The issue of repeated elements is solved by 
[asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)
and exclusion of continuous equal elements from sub-partitions.
[Random choice](https://github.com/leorge/qmisort/wiki/Random-choice)
of pivot avoids other
[malicious input](https://github.com/leorge/qmisort/wiki/Malicious-input) data.
The randomization is limited by the depth of recursion to reduce the cost.
The [median](https://github.com/leorge/qmisort/wiki/Median)
of several elements make quicksort faster than the simplest new quicksort because of efficiency.
Quicksort and
[indirect](https://github.com/leorge/qmisort/wiki/Indirect-sort)
Mergesort are complemental to each other, thus a
[hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)
of them is more faster.
When N is very small, linear insertion sort is the fastest.
Thus a hybrid sort of **Q**uicksort and indirect **M**erge sort and linear **I**nsertion sort
([QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort))
is the fastest in practical element size.  

The following chart exhibits relative elapsed time in various number of elements **N**.
Y axis is normalized **elapsed time / *n*log(*n*)** 
where quick_hole() at N=2^20 is 1.  
![abstract](https://github.com/leorge/qmisort//wiki/images/abstract.png)  
> qsort : linux library qsort(3).  
qsort_med3 : conventional quicksort. Pivot is the median of 3 elemnets.  
quick_hole : the simplest new quicksort.  
quick_random : new quicksort. Pivot is the median of several elements.  
quick_hybrid : hybrid sort of quicksort and indirect Mergesort.  
QMI_sort : QMI sort.  
[data](https://github.com/leorge/qmisort//wiki/text/abstract)  

<!-- In addition, [stable quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slower
than indirect Mergesort.  -->
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
