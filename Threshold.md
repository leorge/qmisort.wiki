There is a need to examine the threshold to switch an algorithm from quicksort to merge sort.  
The following charts exhibit performance of hybrid quicksort qsort_hybrid().
X axis is log2(**Threshold**).
Y axis is relative elapsed time
where the average of qsort_hole() is 1.

![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
![Lopt18_16](https://github.com/leorge/qmisort/wiki/images/Lopt18_16.png)  
![Lopt21_16](https://github.com/leorge/qmisort/wiki/images/Lopt21_16.png)  
> Data for 16 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_16),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_16),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt18_16).  

Line of quick_hybrid() proves the effect of hybrid sort.
Bottom of the line is the most effective range of threshold.  
At the right end,
qsort_hybrid() converge to merge_pointer()
because if the threshold equals to N then quicksort is skipped.
merge_pointer() is slow if amount of array exceeds the cache memory,
thus threshold value should be small to avoid the affect.

If the size of element is large,
the [indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is faster than the array sort.
The following charts exhibits the performance whrere 256 bytes/element.  
![Lopt15_256](https://github.com/leorge/qmisort/wiki/images/Lopt15_256.png)  
![Lopt18_256](https://github.com/leorge/qmisort/wiki/images/Lopt18_256.png)  
![Lopt21_256](https://github.com/leorge/qmisort/wiki/images/Lopt21_256.png)  
> Data for 256 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_256),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_256),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_256).

The bottom of quick_hybrid() is the fastest.

The following charts exhibits the performance in the logarithmic middle size of above.  
![Lopt15_64](https://github.com/leorge/qmisort/wiki/images/Lopt15_64.png)  
![Lopt18_64](https://github.com/leorge/qmisort/wiki/images/Lopt18_64.png)  
![Lopt21_64](https://github.com/leorge/qmisort/wiki/images/Lopt21_64.png)  
> Data for 64 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_64),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_64),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_64).  

In every cases, 2^11 up to 2^15 is the range of bottom.
In this projcet, I decided the default threshold to 2^13=8192 elements.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  
