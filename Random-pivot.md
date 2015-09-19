rand() function, generates a random number,
[is more expensive than a floating-point operation](https://github.com/leorge/CmpFunc/wiki),
It is expensive to choose a random pivot in every partitioning.

    $ for N in 100 1000 10000 100000; do src/random.awk $N | 
    > Debug/Sort -N $N -rD $N -V 1; done | grep random
    quick_random() usec = 37    call = 65    compare = 642     copy = 411
    quick_random() usec = 364   call = 629   compare = 10578   copy = 5665
    quick_random() usec = 5115  call = 6276  compare = 144143  copy = 73446
    quick_random() usec = 53660 call = 62620 compare = 1953159 copy = 876372
rand() are called about 0.6N,
therefore calls of rand() should be limited.
Nevertheless, shuffling data before sort is more expensive
because a shuffling generates random numbers N-1 times to pick up an element.
-D option limits calls of rand() by the depth of recursion.
Default depth is 3, then calls is limited in seven times: 1+2+4=7.

While a single random element is chosen as a pivot,
**reuse** of the random number is not secure for sorted data.
The following commands repeats the test of reuse N times and output the largest 7 comparisons.

    $ src/sorted.awk 12 | xargs echo    # example
    00 01 02 03 04 05 06 07 08 09 10 11
    $ N=10000; src/sorted.awk $N | Debug/Sort -N $N -R $N -ruD 1 -V 1 > depth1
    $ head -5 depth1
    arguments : -N 10000 -R 10000 -ruD 1 -V 1
    qsort(3)       usec = 1524 call = 0    compare = 64608  copy = 0
    quick_random() usec = 2961 call = 5978 compare = 115645 copy = 23912
    quick_random() usec = 1157 call = 6833 compare = 146649 copy = 27332
    quick_random() usec = 3381 call = 7062 compare = 169128 copy = 28248
    $ # Get max. comparisons in the 10th field
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    20398911 20531443 21082578 23116890 29974418 34743762 49995000
-R $N : Repeat the test N times  
-u : reuse random number in Debug build program.  
tail : unix command to output the last part of files  
awk script output comparisons at the 10th filed ($10) after the 2nd line (NR>2).
And the following commands output the largest 7 comparisons.  
depth1 is [here](https://github.com/leorge/qmisort/wiki/text/depth1).  

49995000 comparisons means that
a random number less than 0.0001 or greater than 0.9999 is generated and entirely reused.
Thus, only the first or last element is chosen as a pivot and divided in any partition.

The least, median and 95 percentile of comparisons are below.

    $ awk 'NR>2{print $10}' depth1 | sort -n |
    > awk 'NR==1 || NR==5000 || NR==9500' | xargs echo
    113631 141755 661339
661339 at 95 percentile is about 5 times of median.
The reason why is that the sorted data is not shuffled by partitioning,
when N becomes small enough after several divisions,
only the first/last element is chosen as a pivot subsequently,
then the number of comparisons of the sub-partitions becomes quadratic.
When a random number **p** is in a range [0.0, 1.0);
N is less than 1/p then the first element is chosen while p\<0.5,
N is less than 1/(1-p) then the last element is chosen while p>0.5.
For example, if p is 0.01 then the first element is chosen when N\<=100.

The depth of recursion doesn't solve it as below.
The following test displays the largest comparisons in every depth.

    $ N=10000; src/sorted.awk $N > sorted    # output 0000 to 9999
    $ for D in `seq 1 7`; do  # depth 1 up to 7
    > Debug/Sort -N $N -R $N -ruD $D -V 1 sorted | 
    > awk 'NR>2{print $10}' | sort -n | tail -1; done | xargs echo
    49995000 29809626 22821130 10796913 17806145 8415278 5382376
The simplest solution is to reset the random number to 0.5.

    $ N=10000; src/sorted.awk $N | Debug/Sort -N $N -R $N -rD 1 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    123604 123604 123617 123617 123617 123617 123617
-u option is omitted.

The largest comparison 123617 is less than the median 141755 above.  

However, depth 1 by -D 1 option is not enough.
If the first random number is 0.5 within 1/N,
the behavior of partitioning is same to the choice of the middle element entirely.
The following test displays the largest 7 comparisons in every depth for the
[killer data](https://github.com/leorge/qmisort/blob/master/hole_middle.pl)
for the middle element.

    $ src/hole_middle.pl 12 | xargs echo   # example
    00 02 04 06 08 10 11 03 07 01 09 05
    $ N=1000; src/hole_middle.pl $N > middle  # generate a data
    $ for D in `seq 0 7`; do Debug/Sort -N $N -R $N -rD $D -V 1 middle |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done
    499500 499500 499500 499500 499500 499500 499500
    465484 465484 465484 465484 482231 499500 499500
    302421 313564 315447 334787 337802 375930 407407
    111417 130156 151915 156321 158254 170149 187880
    12647 12991 13167 14803 21082 46328 57805
    12583 12608 12666 12671 12865 13014 13888
    12507 12641 12651 12653 12967 13088 13391
    12323 12327 12501 12605 12670 12674 12959
The first output line is depth zero,
thus a random number is not generated,
then the worst pivot is chosen entirely.
The second line is depth 1,
then the worst case is rare.
5th line or after is deep enough, thus -D 5 option solves it.

Valley data (n-1, n-3, n-5,..., 3, 1, 0, 2, 4,..., n-4, n-2) also is wrong.  

    $ src/valley.awk 16 | xargs echo   # example
    15 13 11 09 07 05 03 01 00 02 04 06 08 10 12 14
    $ N=1000; src/valley.awk $N | Debug/Sort -N $N -hrD 1 -V 1
    arguments : -N 1000 -hrD 1 -V 1
    qsort(3)       usec = 831  call = 0   compare = 5487  copy = 0
    quick_hole()   usec = 642  call = 659 compare = 22099 copy = 5084
    quick_random() usec = 1278 call = 614 compare = 66128 copy = 4631
    $ # random data to compare
    $ src/random.awk $N | Debug/Sort -N $N -hrD 1 -V 1
    arguments : -N 1000 -hrD 1 -V 1
    qsort(3)       usec = 1063 call = 0   compare = 8686  copy = 0
    quick_hole()   usec = 270  call = 696 compare = 11320 copy = 4941
    quick_random() usec = 301  call = 633 compare = 10542 copy = 5714
[valley.awk](https://github.com/leorge/qmisort/blob/master/valley.awk) :
awk script to generate a valley data.  

Comparisons for a valley data is 6 times of comparisons for a random data.  
The following test displays the worst 7 comparisons in every depth for a valley data.

    $ N=1000; src/valley.awk $N > valley
    $ for D in `seq 0 10`; do Debug/Sort -N $N -R $N -rD $D -V 1 valley |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done
    40149 40149 40149 40149 40149 40149 40149
    80248 80248 80653 80774 81512 83203 84092
    117278 118231 118303 122101 122373 123165 133073
    80713 83210 83519 87379 88916 91952 101936
    46901 48304 50133 51529 51938 55629 60686
    32597 33251 37409 37469 38508 39155 56074
    26650 26954 27187 27888 30155 33024 36772
    21980 22350 22693 24544 25160 25413 26555
    18233 19032 19037 19763 20237 23310 24379
    16600 16631 16741 17036 17450 17709 17859
    14391 14403 14608 14888 15148 15696 16231
The convergence is slower than for the killer data of the median element above.
-D option does not guarantee convergence of comparisons.
However if the median of random 3 elements is chosen as a pivot,
the convergence is fast.

    $ N=1000; src/random.awk $N | Debug/Sort -N $N -rC 3 -V 1
    arguments : -N 1000 -rC 3 -V 1
    qsort(3)       usec = 625   call = 0   compare = 8688  copy = 0
    quick_random() usec = 345   call = 627 compare = 10773 copy = 5683
    $ src/valley.awk $N > valley
    $ for D in `seq 0 5`; do Debug/Sort -N $N -R $N -rC 3 -D $D -V 1 valley |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done
    9232 9232 9232 9232 9232 9232 9232
    9624 9624 9624 9625 9625 9625 9625
    9869 9884 9914 9937 9942 9964 10278
    9854 9863 9915 9976 10013 10128 10193
    9827 9836 9848 9886 10019 10070 10470
    9802 9804 9881 9896 9907 10018 10129
-C 3 : Chose a median of random 3 elements as a pivot.
The first element is chosen at random in the first N/3 elements.
Distances between the elements are also N/3.  

The number of comparisons by median of random 3 elements is less than that by single random element.  

Random pivot (depth>0) appears worse than fixed pivot (depth=0).
However, the result above is in the worst case.
The following test exhibits the best case using head command instead of tail command.

    $ N=1000; src/valley.awk $N > valley
    $ for D in `seq 0 3`; do Debug/Sort -N $N -R $N -rC 3 -D $D -V 1 valley |
    > awk 'NR>2{print $10}' | sort -n | head -7 | xargs echo; done
    9232 9232 9232 9232 9232 9232 9232
    9071 9071 9071 9071 9076 9076 9076
    9041 9057 9059 9060 9068 9082 9082
    9010 9027 9044 9045 9059 9059 9063
The least comparisons of random pivot (depth>0) are less than that without random.  

The following test is for valley data with random 3 elements.  

    $ N=`wc valley | awk '{print $1}'`; echo $N
    1000
    $ for D in `seq 0 5`; do Debug/Sort -N $N -R $N -rC 3 -D $D -V 1 valley |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo; done
    9232 9232 9232 9232 9232 9232 9232
    9561 9561 9570 9624 9625 9625 9625
    9981 10030 10062 10065 10074 10088 10153
    9794 9825 9890 9913 9973 9993 10781
    9902 9962 9974 9981 10037 10068 10078
    9943 9968 10003 10042 10077 10280 10330
All of the worst data are less then with a single random element above.

    $ src/hole_middle.pl $N | Debug/Sort -N $N -R $N -rC 3 -D 3 -V 1 |


    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    10210 10216 10244 10248 10298 10384 10462
    $ src/valley.awk $N | Debug/Sort -N $N -R $N -rC 3 -D 3 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    9984 9998 10009 10094 10111 10327 10478


Therefore, the depth 3 (**-D 3**) is enough.

The following chart exhibits performance of quicksort.
X axis is log2(N).
Y axis is normalized **elapsed time / Nlog(N)**
where value of quick_hole at N=2^20 is 1.  
![qsort16](https://github.com/leorge/qmisort/wiki/images/qsort16.png)  
Data is [here](https://github.com/leorge/qmisort/wiki/text/qsort16).  
qsort is GNU library.
qsort_first, qsort_middle, qsort_med3 are conventional quicksort using swaps and slower than qsort.
quick_hole, quick_random and quick_random3 are using a hole and faster than qsort.
quick_hole, is the fastest because of simpleness, but unguarded.
quick_random3 is the second fastest, and **secure**.  
The following test investigates quick_random3() for various data sequences.

    $ N=100000; for s in random.awk nnnn.awk n111.awk n11n.awk n1n1.awk \
    > n1nn.awk nn11.awk nn1n.awk nnn1.awk sorted.awk reverse.awk median3.awk \
    > swap3.pl middle.pl hole_middle.pl valley.awk merge.pl; do src/$s $N | 
    > Debug/Sort -N $N -3D 3 -V 1 | tail -1 | 
    > awk -v s=$s 'BEGIN{OFS="\t"}{$1=s;print}' ; done
    random.awk     usec = 49417 call = 62638 compare = 1810019 copy = 892100
    nnnn.awk       usec = 1273  call = 1     compare = 100002  copy = 4
    n111.awk       usec = 1253  call = 1     compare = 100002  copy = 4
    n11n.awk       usec = 10168 call = 55    compare = 704280  copy = 220
    n1n1.awk       usec = 12495 call = 9     compare = 799962  copy = 50034
    n1nn.awk       usec = 3045  call = 2     compare = 200002  copy = 9
    nn11.awk       usec = 4023  call = 3     compare = 200005  copy = 100009
    nn1n.awk       usec = 1494  call = 2     compare = 100003  copy = 10
    nnn1.awk       usec = 2967  call = 2     compare = 196377  copy = 10
    sorted.awk     usec = 32378 call = 58876 compare = 1508264 copy = 217751
    reverse.awk    usec = 34347	call = 63697 compare = 1520441 copy = 338248
    median3.awk    usec = 31406 call = 69954 compare = 1539105 copy = 260625
    swap3.pl       usec = 34206 call = 66494 compare = 1679074 copy = 584461
    middle.pl      usec = 41698 call = 66608 compare = 1700698 copy = 657231
    hole_middle.pl usec = 48428 call = 66081 compare = 1614165 copy = 600726
    valley.awk     usec = 55881 call = 63976 compare = 1665732 copy = 949937
    merge.pl       usec = 50090 call = 66601 compare = 1820601 copy = 900847
Comparisons for repeated data are less than that of random data,
and comparisons for intentional data are not so different from random data.

Key points of quick_random3() are below.  

1. Use of a hole instead of swaps to reduce copies.
1. Asymmetric loop and excluding continuous equal elements from partitioning for repeated data.
1. A pivot is the middle element if N<9(=3*3).
1. Else a pivot is the median of random 3 elements to prevent from *O*(*n*^2) for intentional data.
1. Calls of rand() is limited by the depth of recursion. Default is 3.
1. Reset the random numbers to 0.5 after the recursive calls reached to the limit.

Next step is the hybrid sort.
Thus, here is the goal of entire quicksort.
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  
[Prev] : [Intentional input](https://github.com/leorge/qmisort/wiki/Intentional-input)  
[Next] : [Indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)  