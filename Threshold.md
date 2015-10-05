[**Rewriting now**]  
There is a need to examine the threshold to switch an algorithm from quicksort to merge sort.  
The following charts exhibit performance of hybrid quicksort.
Line of quick_hybrid() shows the effect of hybrid sort.
Y axis is relative elapsed time
where the average of qsort_hole() is 1.

![Lopt21_16](https://github.com/leorge/qmisort/wiki/images/Lopt21_16.png)  
At the right end,
quick_hybrid() converge to merge_pointer(),
because if the threshold equals to N,
quicksort is skipped.
merge_pointer() is slow if amount of array exceeds the cache memory,
thus the right end of quick_hybrid() is pulled up.

If the size of element is large,
the [indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is faster than the array sort.
![Lopt21_512](https://github.com/leorge/qmisort/wiki/images/Lopt21_512.png)  
At the right end,
line of quick_hybrid() is pulled down,
and the bottom of curve is disappeared.

Therefore, we must observe the curve in the case that
quick_hole() and merge_pointer() are not so different.  
![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
![Lopt18_256](https://github.com/leorge/qmisort/wiki/images/Lopt18_256.png)  
![Lopt21_256](https://github.com/leorge/qmisort/wiki/images/Lopt21_256.png)  
In every charts, 2^11 up to 2^15 is the range of bottom.
I decided the default value of threshold to 2^13=8192 elements.  
> Data and other charts are 
[here](https://github.com/leorge/qmisort/wiki/Charts-of-threshold).  

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  