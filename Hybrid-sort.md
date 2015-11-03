[**Rewriting now**]  
If N is small and a pivot is median of several elements, quicksort decrease efficiency.  
The following table exhibits the efficiency in the rate of division.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -rC l -l 8 -D 3 -V 2 |
    > src/rate.awk | expand -t 5
    quick_random()
         0.0  0.1  0.2  0.3  0.4  0.5  0.6  0.7  0.8  0.9  1
    00   1353                                              361
    01   527            155       305       158            284
    02   309  23   95   164  95   126  91   57   224  29   119
    03   27   58   63   119  110  112  102  61   64   25   
    04   11   20   47   79   57   61   77   49   52   22   2
    05   1    6    14   29   32   53   47   31   17   5    1
    06        1    8    12   23   31   23   18   7    1    
    07             5    8    11   15   10   5    6    1    
    08             2    2    6    6    8    3    1         
    09                  1    5    1    5    3              
    10                  2         2    1    2    1         
    11                       1    1         1              
    12                  1         1                        
    13                                 1                   
> -l 8 option is different from the table in a
[former page](https://github.com/leorge/qmisort/wiki/Choice-of-pivot).

I suggest to switch algorithm to indirect
[merge sort](https://en.wikipedia.org/wiki/Merge_sort)
when N becomes small.
Because the number of comparisons in merge sort is about 10% less than in quicksort as below,
and dependency of merge sort to the sequence of data is small,
however a simple merge sort requires large work space if N is large,
and the number of copies in merge sort is about 2 times in quicksort as below.
Disadvantages of merge sort are reduced in
[indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
and in small N.  
The following command exhibits the differences between merge sort and quicksort.

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -mrqC l -D 3 -A M -l 8 -V 1
    arguments : -N 10000 -mrqC l -D 3 -A M -l 8 -V 1
    qsort(3)       usec = 5926 call = 0     compare = 120465 copy = 0
    merge_sort()   usec = 4416 call = 9999  compare = 120465 copy = 130464
    quick_random() usec = 4326 call = 6194  compare = 132003 copy = 74830
    quick_hybrid() usec = 3874 call = 10000 compare = 121760 copy = 14193
> [merge_sort](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort called by **-m** option.  
[quick_hybrid](https://github.com/leorge/qmisort/blob/master/quick_hybrid.c) : 
Hybrid sort of quicksort called by **-q** option.
indirect merge sort is called by **-A M** option.  

The numbers of comparisons in merge_sort() and quick_hybrid() are comparable,
and the number of copies in quick_hybrid() is the least.  
The reason of difference in number of copies between merge_sort() and quick_random() is that
the number of copies is added number of comparisons and calls in merge sort as below,
on the contrary the probability of copies after comparisons is about 0.5 in quicksort.  
The difference of number in comparisons is the difference of algorithm.

Merge sort divides an array to 2 half sub-array recursively until a sub-array contains 1 element,
then merges back divided two sub-arrays choosing lesser element of them iteratively.
As a result, the merged array is sorted.  
Simple merge sort duplicates source array and use them alternately as below.
Thus, space complexity is *O*(*N*).

    A : (c, d, b, a)      Source array A.

    A : (c, d, b, a)      Duplicate and divide A to B.
    B : (c, d), (b, a)

    A : (c), (d), (b, a)
    B : (c, d), (b, a)    Divide (c, d) in B to A.

    A : (c), (d), (b, a)  Move (c) in A to B,
    B : (c, d), (b, a)    append (d) in A to B.

    A : (-, -), (b), (a)
    B : (c, d), (b, a)    Divide (b, a) in B to A.

    A : (-, -), (b), (a)  Move (b) in B to A,
    B : (c, d), (a, b)    append (a) in B to A.

    A : (-, -, -, -)      Move (a) in B to A,
    B : (c, d), (a, b)    append (b), (c, d) in B to A.

    A : (a, b, c, d)      Discard B.
An element moves after comparison,
and remained element(s) are appended to the merged array without comparison
when one of sub-array empties.
Thus the number of copies is added number of comparisons and calls:
9999 + 120406 = 130405.
The number of calls is N-1,
because every recursive call insert a gap between 2 sub-arrays,
and finally a source array is divided into individual elements
and N-1 gaps are inserted.

If a single element is remained in every merging,
the number of comparisons is maximum.

    $ src/merge.pl 8 | xargs echo
    7 3 5 1 6 2 4 0
    $ N=`echo 2^10 | bc`; src/merge.pl $N | Debug/Sort -N $N -mV 1
    arguments : -N 1024 -mV 1
    qsort(3)     usec = 470   call = 0    compare = 9217 copy = 0
    merge_sort() usec = 272   call = 1023 compare = 9217 copy = 10240
> [merge.pl](https://github.com/leorge/qmisort/blob/master/merge.pl) :
perl script to generate data to maximize the number of comparisons.  

The number of copies is *N*log2(*N*): 1024 \* 10 = 10240.
The number of comparison = 10240 - (N-1) = 9217.  

The number of comparison for random data in average is below.

    $ N=1024; for i in `seq 1 10`; do src/random.awk $N |
    > Debug/Sort -N $N -mV 1 | tail -1 | tee /dev/stderr
    > done | awk '{print $10}' | xargs src/esd.awk
    merge_sort() usec = 482 call = 1023 compare = 8976 copy = 9999
    merge_sort() usec = 300 call = 1023 compare = 8954 copy = 9977
    merge_sort() usec = 329 call = 1023 compare = 8948 copy = 9971
    merge_sort() usec = 288 call = 1023 compare = 8942 copy = 9965
    merge_sort() usec = 313 call = 1023 compare = 8937 copy = 9960
    merge_sort() usec = 315 call = 1023 compare = 8954 copy = 9977
    merge_sort() usec = 346 call = 1023 compare = 8950 copy = 9973
    merge_sort() usec = 376 call = 1023 compare = 8936 copy = 9959
    merge_sort() usec = 309 call = 1023 compare = 8971 copy = 9994
    merge_sort() usec = 345 call = 1023 compare = 8958 copy = 9981
    mean = 8953	esd = 13	  0 %
The number of comparisons in the worst case is 3% more than in a random data: 9217/8953=1.03.
Thus dependency to the sequence of data is small.  

The following chart exhibits relative performance in various N.
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where elapsed time of qsort_hole() at N=2^20=1M is 1.  
X axis is log2(n).  
![QMsort](https://github.com/leorge/qmisort/wiki/images/hybrid_sort16.png)  
> merge_pointer : Indirect merge sort called by **-I m** option.  
[Data](https://github.com/leorge/qmisort/wiki/text/hybrid_sort).  

quick_hybrid is the fastest.

quick_hybrid is secure.

    $ N=100000; for s in random.awk n111.awk n11n.awk n1n1.awk n1nn.awk \
    > nn11.awk nn1n.awk nnn1.awk nnnn.awk sorted.awk reverse.awk median3.awk \
    > middle.pl hole_middle.pl valley.awk merge.pl; do src/$s $N | 
    > Debug/Sort -N $N -qC 3 -D 3 -A m -V 1 | tail -1 | 
    > awk -v s=$s 'BEGIN{OFS="\t"}{$1=s;print}' ; done
    random.awk     usec = 56808 call = 100000 compare = 1639169 copy = 1413658
    n111.awk       usec = 1401  call = 1      compare = 100002  copy = 4
    n11n.awk       usec = 9557  call = 7869   compare = 612389  copy = 65966
    n1n1.awk       usec = 6013  call = 5      compare = 399999  copy = 50018
    n1nn.awk       usec = 2883  call = 2      compare = 200002  copy = 9
    nn11.awk       usec = 5716  call = 4      compare = 300005  copy = 100013
    nn1n.awk       usec = 1493  call = 3      compare = 100003  copy = 8
    nnn1.awk       usec = 2859  call = 2      compare = 187017  copy = 10
    nnnn.awk       usec = 1757  call = 1      compare = 100002  copy = 4
    sorted.awk     usec = 30166 call = 100000 compare = 1032907 copy = 720440
    reverse.awk    usec = 30885 call = 100000 compare = 1036623 copy = 819049
    median3.awk    usec = 27889 call = 100000 compare = 1034775 copy = 715231
    middle.pl      usec = 35623 call = 100000 compare = 1281134 copy = 1051639
    hole_middle.pl usec = 35731 call = 100000 compare = 1267546 copy = 1034622
    valley.awk     usec = 34719 call = 100000 compare = 1145347 copy = 1014291
    merge.pl       usec = 55288 call = 100000 compare = 1590362 copy = 1405218
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  
[Next] : [Threshold](https://github.com/leorge/qmisort/wiki/Threshold)  