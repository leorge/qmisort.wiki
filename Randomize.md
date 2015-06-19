If one element is chosen as a pivot at random,
sorted data is sometimes worst data.
Because if a random number is **p** in [0.0, 1.0),
the first element is chosen if N is less than 1/p when p\<0.5,
the last element is chosen if N is less than 1/(1-p) when p>0.5.
For example,
if p=0.01 or 0.09 and N<100 then the first or last element becomes a pivot.
This is not a rare case.

The following test gets the comparisons with sorted **N** data **N times**.

    $ N=10000; src/sorted.awk $N > data    # output 0000 to 9999
    $ Debug/Sort -N $N -R $N -aV r -r 1 -L 1 -D 1 data > depth1
-R $N repeat test N times  
-V r chooses an element as a pivot at random.  
-r 1 generates a random number once (until depth of recursive call is 1).  
-L 1 while N>1  
data is [here](https://github.com/leorge/qmisort/wiki/text/depth1)  

    $ head -4 depth1
    qsort(3)       usec = 1268 call = 0    compare = 64608    copy = 0
    hybrid_array() usec = 1268 call = 5811 compare = 117366   copy = 21621
    hybrid_array() usec = 1268 call = 8309 compare = 837374   copy = 33236
    hybrid_array() usec = 1268 call = 6366 compare = 129395   copy = 22731
    $ awk 'NR>1{print $10}' depth1 | sort -n > tmp$$    # get comparisons
    $ head -7 tmp$$ | xargs echo    # min.
    113631 113631 113631 113631 113631 113631 113631
    $ tail -7 tmp$$ | xargs echo    # max.
    19973946 20172935 22029563 23631476 27024060 49995000 49995000
49995000 comparisons means that randoms number less than 0.00001 are generated twice.  

To avoid the worst cases, there is several ways.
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