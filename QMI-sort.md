It is said that
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort#Algorithm)
is relatively efficient for small array,
and often is used as a part of hybrid sorting.  

The following chart exhibits efficiency of hybrid sorting with merge sort and insertion sort.
X axis is N to change algorithm from merge sort to insertion sort.
Y axis is normalized processing time where x=1 is 1.0,
because X=1 means entire merge sort.  
![loption](https://github.com/leorge/qmisort/wiki/images/loption.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/lopt).
Shell script is [here](https://github.com/leorge/qmisort/blob/master/lopt.sh).  
Series 16/64/256 is size of an element.  

Really, hybrid sorting is faster than entire merge sort while 5 < X < 23.  




***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  