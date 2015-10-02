[**Rewriting now**]  
There is a need to examine the threshold to switch algorithm from quicksort to merge sort.  
The following charts exhibit performance of qsort_hybrid().
X axis is log2(Threshold).
Y axis is normalized **elapsed time / *n*log(*n*)**
where the average of qsort_hole() is 1.0.

![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
![Lopt18_16](https://github.com/leorge/qmisort/wiki/images/Lopt18_16.png)  
![Lopt21_16](https://github.com/leorge/qmisort/wiki/images/Lopt21_16.png)  
> Data for 16 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_16),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_16),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt18_16).  

At the right end,
qsort_hybrid() converge to merge_pointer()
because if the threshold equals to N then quicksort is skipped.
merge_pointer() becomes slow when amount of array 
[exceeds the cache memory](https://github.com/leorge/qmisort/wiki/Indirect-sort),
thus threshold should be small enough to avoid the affect.

The following charts increase size of element to 256.  
![Lopt15_256](https://github.com/leorge/qmisort/wiki/images/Lopt15_256.png)  
![Lopt18_256](https://github.com/leorge/qmisort/wiki/images/Lopt18_256.png)  
![Lopt21_256](https://github.com/leorge/qmisort/wiki/images/Lopt21_256.png)  
> Data for 256 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_256),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_256),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_256).


The following charts increase size of element to 64.  
![Lopt15_64](https://github.com/leorge/qmisort/wiki/images/Lopt15_64.png)  
![Lopt18_64](https://github.com/leorge/qmisort/wiki/images/Lopt18_64.png)  
![Lopt21_64](https://github.com/leorge/qmisort/wiki/images/Lopt21_64.png)  
> Data for 64 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_64),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_64),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_64).  

In this projcet, I decided the default boundary to 2^13=8192 elements.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  

