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

![Lopt12_16](https://github.com/leorge/qmisort/wiki/images/Lopt12_16.png)  
At the right end,
hybrid_array() converge to merge_index()
because -N $N -L $N option skips quicksort.
At the left end,
hybrid_array() is almost quicksort.  
merge_index() is indirect sorting of merge sort, and is the fastest.
qsort_hole() is faster than hybrid_array() because of simpleness.  
![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
qsort_hole() is faster than merge_index(),
then bottom of hybrid_array() is the fastest.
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

Median of random 3 elements seems the fastest because of simpleness.
The following chart consists of median3 extracted from above.  
![Lopt_median3](https://github.com/leorge/qmisort/wiki/images/Lopt_median3.png)  
Note that the processing time depends on N.
For example when 16 bytes/element,
the average is **686** microseconds when **N=2^12**,
and is **636906** microseconds when **N=2^21**.  
The following chart exhibits when N>=2^18.  
![Lopt_median3](https://github.com/leorge/qmisort/wiki/images/Lopt_median3_LargeN.png)  
The appropriate range of boundary is guessed with 2^14 from 2^8.
There is some way to decide the boundary;
a fixed number, a number correspond to a fixed depth
or fractional depth such as log2(N)/3.
In this projcet, I decided the default boundary to 2^13=8192 elements.
More investigations are required in various configurations of computer.   
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  
