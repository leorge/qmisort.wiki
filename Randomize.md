If one element is chosen as a pivot at random,
sorted data is sometimes worst data.
Because if a random number is **p** in [0.0, 1.0),
the first element is chosen if N is less than 1/p when p\<0.5,
the last element is chosen if N is less than 1/(1-p) when p>0.5.
For example,
if p=0.01 or 0.09 and N<100 then the first or last element becomes a pivot.
This is not a rare case.

The following test gets the comparisons with sorted data **N times**.

    $ N=10000; src/sorted.awk $N > data    # output 0000 to 9999
    $ Debug/Sort -N $N -R $N -aV r -r 1 -L 1 -D 1 data > depth1
-R $N tests N times  
-V r chooses an element as a pivot at random.  
-r 1 generates a random number once (until depth of recursive call is 1).  
-L 1 while N>1  
data is [here](https://github.com/leorge/qmisort/wiki/text/depth1)  

The following test gets the comparisons of worst case and random case
by the simplest quick sort.

    $ src/random.awk $N | Debug/Sort -N $N -hD 1
    arguments : -N 10000 -hD 1
    qsort(3)     usec = 9729 call = 0    compare = 120385 copy = 0
    qsort_hole() usec = 4874 call = 6966 compare = 171434 copy = 64596
    $ Debug/Sort -N 10000 -hD 1 data
    arguments : -N 10000 -hD 1 data
    qsort(3)     usec = 2068   call = 0    compare = 64608    copy = 0
    qsort_hole() usec = 675115 call = 9999 compare = 49995000 copy = 19998
    $ echo 49995000/171434 | bc
    291
Comparisons of the worst case is about 300 times of random data.
Thus, **100 times** of comparisons of random data is near to the worst case in the previous test.

    $ head -4 depth1   # confirm format
    qsort(3)       usec = 1268 call = 0    compare = 64608    copy = 0
    hybrid_array() usec = 1268 call = 5811 compare = 117366   copy = 21621
    hybrid_array() usec = 1268 call = 8309 compare = 837374   copy = 33236
    hybrid_array() usec = 1268 call = 6366 compare = 129395   copy = 22731
    $ awk '$10>17143400{print NR, $0}' depth1  # more than 100 times of random data
    287 hybrid_array() usec = 1268 call = 7316 compare = 17884060 copy = 24631
    959 hybrid_array() usec = 1268 call = 7242 compare = 23631476 copy = 24483
    1131 hybrid_array() usec = 1268 call = 9999 compare = 49995000 copy = 29997
    1222 hybrid_array() usec = 1268 call = 7236 compare = 22029563 copy = 24471
    1228 hybrid_array() usec = 1268 call = 7368 compare = 27024060 copy = 24735
    2441 hybrid_array() usec = 1268 call = 9999 compare = 49995000 copy = 29997
    5234 hybrid_array() usec = 1268 call = 7332 compare = 17535203 copy = 24663
    6833 hybrid_array() usec = 1268 call = 7263 compare = 20172935 copy = 24525
    7429 hybrid_array() usec = 1268 call = 7266 compare = 19973946 copy = 29064
    7529 hybrid_array() usec = 1268 call = 7273 compare = 19541320 copy = 24545
49995000 comparisons means that a random number less than 0.00001 is generated.  

**10 times** of comparisons may be a wrong case.

    $ awk '$10>1714340' depth1 | wc
        128    1664    9088
    $ echo 10000/128 | bc
    78
I guess that once for 78 times is not a rare case.

To avoid this, there is several ways.
As One way, random numbers are generated in every choice of a pivot.


As another way,
randomize is limited by the depth of recursive call,
1回だけと同じリスクがある。
この辺りはQMソートの後で良い。マージソートに至るまでは乱数を生成しても良いのではないか。

Therefore, pivot must be median of plural elements.

***
[up] :  
[Prev] :  
[Next] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  