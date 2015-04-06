[**Rewriting now..**]  
[Time complexity](https://en.wikipedia.org/wiki/Time_complexity) of
Quicksort is [*O*](https://en.wikipedia.org/wiki/Big_O_notation)(*n*^2) in the worst case.
This is a demerit of Quicksort.  
Whereas, time complex of
[merge sort](https://en.wikipedia.org/wiki/Merge_sort)
is *O*(*n* log*n*)
in the [worst case](https://en.wikipedia.org/wiki/Sorting_algorithm#Comparison_of_algorithms).
This is a **merit** of merge sort.  
The following list exhibits comparisons and copies in 3 cases: the worst, a random and the best.  

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=100000; src/merge.pl $N | Debug/Sort -N $N -mV 1    # worst case
    arguments : -N 100000 -mV 1
    qsort(3)     usec = 44603 call = 0     compare = 1559521 copy = 0
    merge_sort() usec = 50437 call = 99999 compare = 1559521 copy = 1659520
    $ src/random.awk $N | Debug/Sort -N $N -mV 1            # random data
    arguments : -N 100000 -mV 1
    qsort(3)     usec = 56363 call = 0     compare = 1536492 copy = 0
    merge_sort() usec = 65555 call = 99999 compare = 1536492 copy = 1636491
    $ seq -w 0 99999| Debug/Sort -N $N -mV 1                # best case
    arguments : -N 100000 -mV 1
    qsort(3)     usec = 18803 call = 0     compare = 815024  copy = 0
    merge_sort() usec = 26668 call = 99999 compare = 815024  copy = 915023
[merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
Perl script to generate a worst case.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
entire merge sort.  

Comparisons and copies in the worst case is not so different from a random case.  
Comparisons of merge_sort() is less than qsort_log2() as below.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mB 300 -V 1
    arguments : -N 100000 -2mB 300 -V 1
    qsort(3)     usec = 50345 call = 0     compare = 1536499 copy = 0
    merge_sort() usec = 52763 call = 99999 compare = 1536499 copy = 1636498
    qsort_log2() usec = 46831 call = 62960 compare = 1722024 copy = 903365
This is another **merit** of merge_sort().  
However, merge sort have 2 **demerit**.
In Quicksort, probability of copies to comparisons is about 0.5; 903364 / 1722024 = 0.54.
Whereas, copies in merge_sort() are comparisons + calls; 1536499 + 99999 = 1636498.
Therefore, Copies in merge_sort() are more than qsort_log2().
This is a **demerit** of merge sort.  
Space complexity *O*(*n*) is a 
[issue](https://en.wikipedia.org/wiki/Merge_sort#Variants)
of simple merge sort.
For example,
[MergeX.java](http://algs4.cs.princeton.edu/22mergesort/MergeX.java.html)
is an optimized merge sort written by
[Robert Sedgewick](http://www.cs.princeton.edu/~rs)
and [Kevin Wayne](http://www.cs.princeton.edu/~wayne),
that copies an source array and use them alternately.

    A : (3, 1, 2, 0)        Source array A

    A : (3, 1, 2, 0)        Copy and divide A to B
    B : (3, 1), (2, 0)

    A : (3), (1), (2), (0)
    B : (3, 1), (2, 0)      Divide B to A

    A : (3), (1), (2), (0)  Merge A to B
    B : (1, 3), (0, 2)      

    A : (0, 1, 2, 3)        
    B : (1, 3), (0, 2)      Merge B to A

    A : (0, 1, 2, 3)        Discard B
Copy of the source array requires a large memory if N is large.
This is another **demerit** of merge sort.
However, limiting N hides these demerits of merge sort.
On the contrary, efficiency of Quicksort is decreased when N is small.
Thus, Quicksort and merge sort are complementary to each other.
A hybrid sorting of them is a good idea.  

I think that a boundary number of elements to change algorithm from Quicksort to merge sort
should be determined by experimental observation.  
The following charts are average for 10 random data.
X axis is a log2(boundary number).
Y axis is normalized elapsed time, where average of qsort_hole() is 1.  
![Bopt21](https://github.com/leorge/qmisort/wiki/images/Bopt21.png)  
Data is here.  
N=2^21 : [text](https://github.com/leorge/qmisort/wiki/text/Bopt21)  
N=2^18 : [text](https://github.com/leorge/qmisort/wiki/text/Bopt18),
[chart](https://github.com/leorge/qmisort/wiki/images/Bopt18.png)  
![Bopt12](https://github.com/leorge/qmisort/wiki/images/Bopt12.png)  




**When a depth of recursion call is reached to 1/3,**
Quicksort is changed to merge sort.
Then, number of element **X** passed to a recursive function is decreased to **N^(2/3)**.
Because...  

    X = N / 2^d   (d:depth)
    2^d = N / X
    d = log2(N / X)
    Here, d = log2(N) / 3   in this hybrid sorting
    log2(N) / 3 = log2(N) - log2(X)
    log2(N) = 3log2(N) - 3log2(X)
    3log2(X) = 2log2(N)
    X^3 = N^2
    X = N^(2/3)
Therefore, space complexity of merge sort is reduced to ***O*(*n*^(2/3))**.
When N is 2^15=32768, merge sort begin at n < 2^10(=1024).
The issue of space complexity is solved in this hybrid sorting.  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2maV 1 -A a -P 3
    arguments : -N 100000 -2maV 1 -A a -P 3
    qsort(3)     usec = 53222 call = 0      compare = 1536328 copy = 0
    qsort_log2() usec = 60170 call = 62399  compare = 1719579 copy = 906191
    merge_sort() usec = 65840 call = 99999  compare = 1536328 copy = 1636327
    array_sort() usec = 56941 call = 100000 compare = 1611996 copy = 1316226
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c)
: Array sorting of hybrid of Quicksort and merge sort.
Actually, N^(2/3) is used to change algorithm.  
Comparisons in array_sort() is reduced from qsort_log2().
Copies in array_sort() is reduced from merge_sort().
array_sort() is faster than them at a glance.
**QM sort** is an abbreviation of **Q**uick sort and **M**erge **sort**.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] :  [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  