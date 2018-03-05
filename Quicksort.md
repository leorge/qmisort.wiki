### Performance of [quicksort](https://en.wikipedia.org/wiki/Quicksort).

When an input data is sorted, choice of the **middle** element as a pivot provides the best performances.
The following list demonstrates this case when N=15 and the pivot is omitted from partitioning.  

    (a, b, c, d, e, f, g, h, i, j, k, l, m, n, o)  
    (a, b, c, d, e, f, g) h (i, j, k, l, m, n, o)  
    (a, b, c) d (e, f, g) h (i, j, k) l (m, n, o)  
    (a) b (c) d (e) f (g) h (i) j (k) l (m) n (o)  

N in the partitions reduces almost half such as 15, 7, 3, 1. 
Like this, if we always choose the median element as a pivot in every recursive calls, 
sub-partitions are almost half of the array. 
Then the depth of recursive calls is log2(N) or less, since n=1=N/2\*\*d.

On the contrary, 
the smallest/largest element as a pivot against sorted data provides worst performances. 
The following list demonstrates this case where a pivot is the last element when N=4.  

    (a, b, c, d)
    (a, b, c) d
    (a, b) c, d
    (a) b, c, d

N in the partition decreases by one such as N-1, N-2, N-3, … , 1; 
thus, the number of recursive calls is **N-1**.  

The following list shows the numbers of calls, comparisons and copies of elements in these cases. 
These numbers and the performance of algorithms are evaluated by executable programs 
written in [C language](https://en.wikipedia.org/wiki/C_%28programming_language%29) 
with Eclipse 3.8.1 
on Linux Mint. 
Eclipse generates two executables to debug and to release. 
The numbers are measured by a debug build program.

