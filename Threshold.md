[**Rewriting now**]  
The following charts exhibit performance of qsort_hybrid()
to decide a cut off number to change algorithm.
X axis is log2(**B**oundary).
Names of data series (random, median3, various, log2) mean how to choose a pivot.
Y axis is normalized **elapsed time / *n*log(*n*)**
where average of qsort_hole() is 1.0.

![Lopt12_16](https://github.com/leorge/qmisort/wiki/images/Lopt12_16.png)  
At the right end,
qsort_hybrid() converge to merge_index()
because -N $N -L $N option skips quicksort.
At the left end,
qsort_hybrid() is almost quicksort.  
merge_index() is indirect merge sort, and is the fastest.
qsort_hole() is faster than qsort_hybrid() because of simpleness.  
![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
qsort_hole() is faster than merge_index(),
then bottom of qsort_hybrid() is the fastest.
![Lopt18_16](https://github.com/leorge/qmisort/wiki/images/Lopt18_16.png)  
merge_index() is very slow because amount of array exceeds cache memory.
![Lopt21_16](https://github.com/leorge/qmisort/wiki/images/Lopt21_16.png)  
Data for 16 bytes/element :
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Lopt12_16)
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_16),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_16),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt18_16).  

The following charts increase size of element to 64.  
![Lopt12_64](https://github.com/leorge/qmisort/wiki/images/Lopt12_64.png)  
![Lopt15_64](https://github.com/leorge/qmisort/wiki/images/Lopt15_64.png)  
![Lopt18_64](https://github.com/leorge/qmisort/wiki/images/Lopt18_64.png)  
![Lopt21_64](https://github.com/leorge/qmisort/wiki/images/Lopt21_64.png)  
Data for 64 bytes/element :
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Lopt12_64),
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_64),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_64),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_64).  

The following charts increase size of element to 256.  
![Lopt12_256](https://github.com/leorge/qmisort/wiki/images/Lopt12_256.png)  
![Lopt15_256](https://github.com/leorge/qmisort/wiki/images/Lopt15_256.png)  
![Lopt18_256](https://github.com/leorge/qmisort/wiki/images/Lopt18_256.png)  
![Lopt21_256](https://github.com/leorge/qmisort/wiki/images/Lopt21_256.png)  
Data for 256 bytes/element :
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Lopt12_256),
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_256),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_256),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_256).

If merge_index() is faster than qsort_hole() then merge_index() is the fastest,
else bottom of hybrid_sort() is the fastest.  
A single random element is slow.
Thus median of several elements is efficient,
however the differences are small between median3, various and log2.  

Median of 3 random elements seems the fastest because of simpleness.
The following chart consists of median3 extracted from above.  
![Lopt_median3](https://github.com/leorge/qmisort/wiki/images/Median3_16.png)  
![Lopt_median3](https://github.com/leorge/qmisort/wiki/images/Median3_64.png)  
![Lopt_median3](https://github.com/leorge/qmisort/wiki/images/Median3_256.png)  
In this projcet, I decided the default boundary to 2^13=8192 elements.  



***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  

