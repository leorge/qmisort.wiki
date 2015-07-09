[**Rewriting now**]  
There are 2 considerations about QM sort:
How many elements to choose for a pivot,
When should algorithm be changed to merge sort.  
There are 4 options of hybrid_array() to choose a pivot.
**-V r** option chooses a single random element.
**-V 3** option chooses a median of random 3 elements;
the first element is chosen in the first N/3 elements at random,
and distances between element are also N/3.
Three pointers hold addresses of these elements,
and elements are compared to find a median element.
**-V v** option chooses a median of k (default is 5) elements.
k is modified by `(k-1) OR 1` to be odd number.
An index array in size k is created and pointers of elements are stored.
The first element is chosen in the first N/k elements at random,
and distances between element are also N/k.
Then the index is sorted to choose a median element.
**-V l** option chooses a median of about log2(n) elements like -V v option;
n is number of elements in a partition.
log2(n) is modified to odd number as above.
if n=31 then median of 3 elements: not too small.
if n=2M then median of 21 elements: not too large.

The following charts exhibit performance of hybrid_array()
in every boundary to change algorithm.
where average of qsort_hole() is 1.0.
X axis is log2(**B**oundary N).
Series names random, median3, various and log2 means how to choose a pivot in hybrid_array().  
![Bopt12_16](https://github.com/leorge/qmisort/wiki/images/Bopt12_16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt12_16).  
At the left end,
hybrid_array() changes algorithm from quicksort to merge_index() when N<=8.
At the right end,
hybrid_array() converge to merge_index()
because -N $N -L $N option skips quicksort to merge_index().  
merge_index() is the fastest,
partially median3 is the fastest.  
![Bopt15_16](https://github.com/leorge/qmisort/wiki/images/Bopt15_16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt15_16).  
All of hybrid_array() is faster than merge_index() at the bottom of curve.
Especially Median3 seems the fastest.  
![Bopt18_16](https://github.com/leorge/qmisort/wiki/images/Bopt18_16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt18_16).  
merge_index() becomes very slow because of
[indirect sorting](https://github.com/leorge/qmisort/wiki/Indirect-sorting),
and right of hybrid_array() are pulled up.
![Bopt21_16](https://github.com/leorge/qmisort/wiki/images/Bopt21_16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt21_16).  
Appropriate boundary seems in range (2^9, 2^16).  

Conclusion to here is that,
if imerge_sort() is faster than qsort_hole() then imerge_sort() is the fastest,
if imerge_sort() is very slower than qsort_hole() then median3 hybrid_sort() is the fastest.
It is necessary to observe when imerge_sort() and qsort_hole() is not so different.  

![Bopt12_64](https://github.com/leorge/qmisort/wiki/images/Bopt12_264.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt12_264).  
![Bopt15_64](https://github.com/leorge/qmisort/wiki/images/Bopt15_264.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt15_264).  
![Bopt18_64](https://github.com/leorge/qmisort/wiki/images/Bopt18_264.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt18_264).  
![Bopt21_64](https://github.com/leorge/qmisort/wiki/images/Bopt21_264.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt21_264).  

![Bopt12_256](https://github.com/leorge/qmisort/wiki/images/Bopt12_256.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt12_256).  
![Bopt15_256](https://github.com/leorge/qmisort/wiki/images/Bopt15_256.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt15_256).  
![Bopt18_256](https://github.com/leorge/qmisort/wiki/images/Bopt18_256.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt18_256).  
![Bopt21_256](https://github.com/leorge/qmisort/wiki/images/Bopt21_256.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/Bopt21_256).  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [QM sort](https://github.com/leorge/qmisort/wiki/QM-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  