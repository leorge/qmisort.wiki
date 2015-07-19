[**Rewriting now**]  
There are 2 issues in QM sort:
How many elements to choose for a pivot,
and when should algorithm be changed to merge sort.  
hybrid_array() has 4 options to choose a pivot.
**-V r** option chooses a single random element.
**-V 3** option chooses a median of random 3 elements;
the first element is chosen in the first N/3 elements at random,
and distances between element are also N/3.
Three pointers p1, p2, p3 hold pointer to them,
and compared as below.

    pivot = (comp(p1, p3) < 0 ?
            (comp(p2, p1) < 0 ? p1: (comp(p2, p3) < 0 ? p2 : p3)) :
            (comp(p2, p3) < 0 ? p3: (comp(p2, p1) < 0 ? p2 : p1)));
**-V v** option chooses a median of k (default is 5) elements with index table.
k is modified by `(k-1) OR 1` to be odd number.
The first element is chosen in the first N/k elements at random,
and distances between element are also N/k.
The index table holds k pointers,
and partial array is sorted in the side that includes middle element.  

    (c, e, d, a, b)   sort pointers. pivot is the last pointer b.
    (a, b, d, e, c)   sorted.
     a, b (d, e, c)   sort a partial array (d, e, c). pivot is c.
          (c, e, d)   sorted.
           c,(e, d)   c is the pointer to a pivot
**-V l** option chooses a median of about log2(n) elements like -V v option;
n is a number of elements in a partition.
log2(n) is modified to odd number as above.
When n=2M, median of 21 elements is not too large.
When n=31, median of 3 elements is not too small.

The following charts exhibit performance of hybrid_array()
to decide a cut off number to change algorithm.
X axis is log2(**B**oundary).
Names of data series (random, median3, various, log2) mean how to choose a pivot.
Y axis is normalized **elapsed time / *n*log(*n*)**
where average of qsort_hole() is 1.0.

![Bopt12_16](https://github.com/leorge/qmisort/wiki/images/Bopt12_16.png)  
At the right end,
hybrid_array() converge to merge_index()
because -N $N -L $N option skips quicksort.
At the left end,
hybrid_array() is almost quicksort.  
merge_index() is indirect sorting of merge sort, and is the fastest.
qsort_hole() is faster than hybrid_array() because of simpleness.  
![Bopt15_16](https://github.com/leorge/qmisort/wiki/images/Bopt15_16.png)  
qsort_hole() is faster than merge_index(),
then bottom of hybrid_array() is the fastest.
![Bopt18_16](https://github.com/leorge/qmisort/wiki/images/Bopt18_16.png)  
merge_index() is very slow because amount of array exceeds cache memory.
![Bopt21_16](https://github.com/leorge/qmisort/wiki/images/Bopt21_16.png)  
Data for 16 bytes/element :
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Bopt12_16)
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Bopt15_16),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Bopt18_16),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Bopt18_16).  
The appropriate range of boundary is guessed with 2^16 from 2^8.  
![Bopt12_64](https://github.com/leorge/qmisort/wiki/images/Bopt12_64.png)  
![Bopt15_64](https://github.com/leorge/qmisort/wiki/images/Bopt15_64.png)  
![Bopt18_64](https://github.com/leorge/qmisort/wiki/images/Bopt18_64.png)  
![Bopt21_64](https://github.com/leorge/qmisort/wiki/images/Bopt21_64.png)  
Data for 64 bytes/element :
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Bopt12_64),
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Bopt15_64),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Bopt18_64),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Bopt21_64).
![Bopt12_256](https://github.com/leorge/qmisort/wiki/images/Bopt12_256.png)  
![Bopt15_256](https://github.com/leorge/qmisort/wiki/images/Bopt15_256.png)  
![Bopt18_256](https://github.com/leorge/qmisort/wiki/images/Bopt18_256.png)  
![Bopt21_256](https://github.com/leorge/qmisort/wiki/images/Bopt21_256.png)  
Data for 256 bytes/element :
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Bopt12_256),
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Bopt15_256),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Bopt18_256),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Bopt21_256).

If merge_index() is faster than qsort_hole() then merge_index() is the fastest,
else bottom of hybrid_sort() is the fastest.  
A single random element is slow.
Thus median of several elements is efficient,
however the differences are small between median3, various and log2.  

Median of random 3 elements seems the fastest because of simpleness.
The following chart consists of median3 extracted from above.  
![Bopt_median3](https://github.com/leorge/qmisort/wiki/images/Bopt_median3.png)  
Note that the processing time depends on N.
For example when 16 bytes/element,
the average is **686** microseconds when **N=2^12**,
and is **636906** microseconds when **N=2^21**.  
The following chart exhibits when N>=2^18.  
![Bopt_median3](https://github.com/leorge/qmisort/wiki/images/Bopt_median3_LargeN.png)  

    $ ./Bopt.awk Bopt*
    log2(B)	  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21
    random	        1     8  6 10 12 27 18 25 10  3                  
    median3	        1  5 16 19 24 15 18 14  5  3                     
    various	           1 12 10 16 22 28 12 13  6                     
    log2(N)	           1  8  5 17 16 29 16 14 12     1  1            

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  