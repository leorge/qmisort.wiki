I improved
[Quicksort](https://en.wikipedia.org/wiki/Quicksort) fast and
[secure](https://github.com/leorge/qmisort/wiki/Secure-quicksort).
[Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
reduces the number of copies about 1/3,
then the simplest new Quicksort becomes faster than the linux library qsort(3).
The [issue of repeated elements](https://en.wikipedia.org/wiki/Quicksort#Repeated_elements)
is solved by 
[asymmetric loop](https://github.com/leorge/qmisort/wiki/Asymmetric-loop)
and excluding continuous equal elements in partitioning.
Median of 3, 5 and logarithmic
[random](https://github.com/leorge/qmisort/wiki/Random-pivot) elements
[as a pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)
avoids other
[malicious input](https://github.com/leorge/qmisort/wiki/Malicious-input) data.
[Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)
of **Q**uicksort,
[indirect](https://github.com/leorge/qmisort/wiki/Indirect-sort)
[**M**erge  sort](https://en.wikipedia.org/wiki/Merge_sort)
and accelerated linear
[**I**nsertion sort](https://en.wikipedia.org/wiki/Insertion_sort)
([QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort))
is the fastest in practical element size.  

The following chart exhibits relative elapsed time in various N.
Y axis is normalized **elapsed time / *n*log(*n*)** 
where quick_hole() at N=2^20 is 1.  
![abstract](https://github.com/leorge/qmisort//wiki/images/abstract.png)  
> qsort : linux library qsort(3).  
qsort_med3 : conventional Quicksort. Pivot is the median of 3 elemnets.  
quick_hole : the simplest new Quicksort.  
quick_hybrid : hybrid Quicksort (QMI sort).  
[data](https://github.com/leorge/qmisort//wiki/text/abstract)  

<!-- In addition, [stable Quicksort](https://github.com/leorge/qmisort/wiki/Stable-sort) is slower
than indirect Mergesort.  -->
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
