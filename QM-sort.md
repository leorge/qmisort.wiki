[Time complexity](https://en.wikipedia.org/wiki/Time_complexity)
of Quicksort is *O*(*N*^2) in the worst case.
This is a demerit of Quicksort.
Time complexity of [merge sort](https://en.wikipedia.org/wiki/Merge_sort)
is *O*(*N*log(*N*))
in the [worst case](https://en.wikipedia.org/wiki/Sorting_algorithm#Comparison_of_algorithms).
This is a **merit** of merge sort.  
<!-- The following list exhibits comparisons and copies of merge sort in 3 cases:
the worst, a random and the best.  -->

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=`echo 2^16 | bc`
    $ src/merge.pl $N | Debug/Sort -N $N -mD 1    # intentional worst data
    arguments : -N 65536 -mD 1
    qsort(3)     usec = 19596 call = 0     compare = 983041 copy = 0
    merge_sort() usec = 25013 call = 65535 compare = 983041 copy = 1048576
    $ src/random.awk $N | Debug/Sort -N $N -mD 1  # random data
    arguments : -N 65536 -mD 1
    qsort(3)     usec = 36381 call = 0     compare = 965556 copy = 0
    merge_sort() usec = 37699 call = 65535 compare = 965556 copy = 1031091
<!--
    $ seq -w 0 99999| Debug/Sort -N $N -mD 1      # best case: sorted data
    arguments : -N 65536 -mD 1
    qsort(3)     usec = 18430 call = 0     compare = 524288 copy = 0
    merge_sort() usec = 15696 call = 65535 compare = 524288 copy = 589823
    $ src/nnnn.awk $N | Debug/Sort -N $N -mD 1    # another best case: same data
    arguments : -N 65536 -mD 1
    qsort(3)     usec = 16167 call = 0     compare = 524288 copy = 0
    merge_sort() usec = 21420 call = 65535 compare = 524288 copy = 589823
-->
[merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
Perl script to generate data for a worst case.  
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
entire merge sort.  

<!-- All of calls are 1+2+4+8+...+2^15=2^16-1=65535.  -->
<!--
In the best case,
all of elements in a list is not larger than another list.
When a list becomes empty,
the another list is entirely remained and appended to the merge list without comparison.
Thus, about N/2 elements are compared in every recursion depth.
Depth of recursion is log2(N).
Therefore comparisons is about **N\*log2(N)/2**.
When N=2^16=65536, comparisons is 65536\*16/2=524288.
See above.  
In the worst case,
when a list becomes empty, another list holds **one** element.
The remained element is appended to the merge list without comparison.
Thus, the number of merged lists is the number of remained elements.
At the depth d(=0,...,log2(N) -1),
There is about 2^d lists.
Therefore comparisons is about N\*log2(N)-(1+2+4+8+..+2^(log2(N)-1))
= N\*log2(N)-(N-1)
~ **N\*log2(N)-N**.
**-N** is the factor of remained elements.
When N=2^16=65536, comparisons is 65536\*16-65535=983041.  
The factor can't be ignored,
therefore comparisons of worst case is less than 2 times of the best case.  
-->
Comparisons and copies in a random case is not so different from the worst case.
In the case above, comparisons is only 2% increased: 983041/965558=1.018.  

Comparisons of merge_sort() is less than quicksort as below.
This is another **merit** of merge_sort().  

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -d3mhD 1 -aV r -L 8 -A 3
    arguments : -N 100000 -d3mhD 1 -aV r -L 8 -A 3
    qsort(3)       usec = 57375 call = 0     compare = 1536218 copy = 0
    merge_sort()   usec = 57262 call = 99999 compare = 1536218 copy = 1636217
    qsort_middle() usec = 63825 call = 63678 compare = 2167519 copy = 1348101
    qsort_med3()   usec = 59899 call = 63542 compare = 1876831 copy = 1368738
    qsort_hole()   usec = 51711 call = 69525 compare = 2059995 copy = 799227
    hybrid_array() usec = 58028 call = 78863 compare = 2080648 copy = 978535
hybrid_array() choose a middle element as a pivot if N<=8 by command options -L 8 -A 3.  

However, merge sort have 2 **demerits** against quick sort.
In Quicksort, probability of copies against comparisons is about 0.5.
Copies in merge_sort() are comparisons + calls; 1536218 + 99999 = 1636217.
Thus, Copies in merge_sort() is much more than quick sort.
This is a **demerit** of merge sort and merit of quick sort.  

Space complexity of quick sort is *O*(log(*n*)),
and space complexity of conventional merge sort is *O*(*n*).
This is another **demerit** of merge sort and merit of quick sort.  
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

The most efficient pivot in quick sort is the median element,
and the least efficient pivot is the smallest/largest element.  
The following table is the rate of division in partitioning in median-of-3.
Rate is `left / (left + right)` in number of elements.
A range of 0.5 is [0.45, 0.55).  

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -3D 2 |
    > src/rate.awk | expand -t 4
    qsort_med3()
        0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1
    00  640                                     1034
    01  334         222     465     229         411
    02  151 25  103 181 118 164 106 66  237 20  180
    03      39  49  103 104 139 100 94  86  37  4
    04      14  50  46  62  82  77  51  43  13  6
    05  1   12  23  29  33  38  36  28  29  6   
    06      9   7   13  25  19  15  18  13  2   3
    07      4   7   8   14  12  7   8   7   5   
    08      1   4   4   3   5   5   4   3   3   
    09          1   1   6   2       2   1   1   
    10                  3   2       2   1       
    11                  2       1               
    12      1       1       1                   
    13                          1               
Efficiency is decreased when N is small.

Therefore, Quicksort and merge sort are complementary to each other.
A hybrid sorting of them is a good combination.
I named it **QM sort** that is an abbreviation of **Q**uicksort and **M**erge sort.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2mhaV 1 -A a -B 1000
    arguments : -N 100000 -2mhaV 1 -A a -B 1000
    qsort(3)     usec = 51451 call = 0      compare = 1536141 copy = 0
    merge_sort() usec = 53004 call = 99999  compare = 1536141 copy = 1636140
    qsort_hole() usec = 46056 call = 69524  compare = 2013677 copy = 803086
    qsort_log2() usec = 52651 call = 62825  compare = 1764970 copy = 898576
    array_sort() usec = 56821 call = 100000 compare = 1651353 copy = 1256915
[merge_sort()](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
Merge sort.  
[array_sort()](https://github.com/leorge/qmisort/blob/master/array_sort.c) :
Hybrid sorting of Quicksort and another sorting algorithm set by **-A** option.  
**-A a** option set merge sort.  
**-B** option sets a boundary number to change algorithm from Quicksort.  

Copies of merge_sort() and array_sort() are too large,
and they are slow at a glance.
Therefore, index sorting of merge sort is better.
Index sorting is explained in the
[next page](https://github.com/leorge/qmisort/wiki/Index-sorting).
**-A m** option set index sorting of merge sort.

    $ N=100000; src/random.awk $N | Debug/Sort -N $N -2MhaV 1 -A m -B 1000
    arguments : -N 100000 -2MhaV 1 -B 1000
    qsort(3)      usec = 50398 call = 0      compare = 1536131 copy = 0
    imerge_sort() usec = 59272 call = 99999  compare = 1536131 copy = 100012
    qsort_hole()  usec = 53890 call = 69552  compare = 2031815 copy = 800265
    qsort_log2()  usec = 53023 call = 62906  compare = 1768003 copy = 897519
    array_sort()  usec = 51519 call = 100000 compare = 1741140 copy = 437970
[imerge_sort()](https://github.com/leorge/qmisort/blob/master/imerge_sort.c) :
Index sorting of merge sort.  

Comparisons and copies of array_sort() are intermediate between Quicksort and merge sort.
array_sort() is the fastest at a glance.  

The following charts exhibit the relation of boundary number to various N.
Data series of each array_sort() are average of 10 random data.
Data series of other functions are average of 30 random data.
X axis is a log2(B), where **B** is a boundary number.
Y axis is normalized **elapsed time / *n*log(*n*)**, where average of qsort_hole() is 1.  
![Bopt21](https://github.com/leorge/qmisort/wiki/images/Bopt21.png)  
Scheme of Quicksort in array_sort() is set by -P option in a command line.
qsort_array(rand.) choose an element at random as a pivot.
qsort_array(rand.3) choose an median of random 3 elements as a pivot.
qsort_array(log2) choose an median of random log2 elements as a pivot.  
Array_sort() is almost Quicksort at leftmost,
merge sort at rightmost.   
![Bopt18](https://github.com/leorge/qmisort/wiki/images/Bopt18.png)  
![Bopt15](https://github.com/leorge/qmisort/wiki/images/Bopt15.png)  
![Bopt12](https://github.com/leorge/qmisort/wiki/images/Bopt12.png)  
Data :
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Bopt21),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Bopt18),
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Bopt15),
[N=2^12](https://github.com/leorge/qmisort/wiki/text/Bopt12)  
Data series of array_sort(med.3) and array_sort(log2) are resembles if B < 2^10.
And they are faster than qsort_hole() if B > 2^8.  

I determined the boundary to **1000** here.
Size of index is 2\*1000\*sizeof(void\*)=16000 bytes.
Thus, space complexity of merge sort in QM sort is *O*(1).  
array_sort(log2) is not faster than array_sort(med.3),
Therefore, array_sort(med.3) is enough.  

The following chart exhibits performance of QM sort in various N.
Every data series are average of 10 random data.
Y axis is normalized **elapsed time / *n*log(*n*)** where value of qsort(3) at N=2^20 is 1.  
![Array16](https://github.com/leorge/qmisort/wiki/images/array16.png)  
Raw data is [here](https://github.com/leorge/qmisort/wiki/text/eval16).  
array_sort() and qsort_hole() are comparable in processing time.  
However, array_sort() is tolerant of 
[intentional data](https://github.com/leorge/qmisort/wiki/Intentional-input).  
sorted data :

    $ N=10000; src/sorted.awk $N | Debug/Sort -N $N -haV 1 -B 1000
    arguments : -N 10000 -haV 1 -B 1000
    qsort(3)     usec = 2741   call = 0     compare = 64608    copy = 0
    qsort_hole() usec = 668925 call = 9999  compare = 49995000 copy = 19998
    array_sort() usec = 1762   call = 10000 compare = 84589    copy = 56
same data :

    $ for i in `seq 1 $N`; do echo 9999; done | Debug/Sort -N $N -haV 1 -B 1000
    arguments : -N 10000 -haV 1 -B 1000
    qsort(3)     usec = 1839   call = 0    compare = 64608    copy = 0
    qsort_hole() usec = 694171 call = 9999 compare = 49995000 copy = 19998
    array_sort() usec = 160    call = 1    compare = 10002    copy = 4
median-of-3 killer :

    $ src/median3.awk $N | Debug/Sort -N $N -haV 1 -B 1000
    arguments : -N 10000 -haV 1 -B 1000
    qsort(3)     usec = 6498   call = 0     compare = 74594    copy = 0
    qsort_hole() usec = 361583 call = 5000  compare = 25000000 copy = 19999
    array_sort() usec = 2372   call = 10000 compare = 96285    copy = 10063
valley pattern :

    $ src/valley.awk $N | Debug/Sort -N $N -haV 1 -B 1000
    arguments : -N 10000 -haV 1 -B 1000
    qsort(3)     usec = 1811 call = 0     compare = 71807  copy = 0
    qsort_hole() usec = 8275 call = 6649  compare = 403154 copy = 67196
    array_sort() usec = 3202 call = 10000 compare = 96509  copy = 29890

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  
[Next] :  [Index sorting](https://github.com/leorge/qmisort/wiki/Index-sorting)  