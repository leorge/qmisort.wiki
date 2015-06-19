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
    arguments : -N 10000 -R 10000 -aV r -r 1 -L 1 -D 1 data
    qsort(3)       usec = 1268 call = 0    compare = 64608    copy = 0
    hybrid_array() usec = 1268 call = 5811 compare = 117366   copy = 21621
    hybrid_array() usec = 1268 call = 8309 compare = 837374   copy = 33236
    hybrid_array() usec = 1268 call = 6366 compare = 129395   copy = 22731
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    19973946 20172935 22029563 23631476 27024060 49995000 49995000
49995000 comparisons means that random number less than 0.00001 are generated twice.  

Median of random 3 elements resolve this problem.
The first element is at p\*(N/3) in the list, here p is a random number [0,1).
Distance between other elements are N/3.

    $ N=10000; Debug/Sort -N $N -R $N -aV 3 -r 1 -L 1 -D 1 data > depth3
    $ awk 'NR>2{print $10}' depth3 | sort -n > tmp$$  # extract comparisons
    $ head -7 tmp$$ | xargs echo         # min.
    130241 130259 130398 130430 130444 130471 130487
    $ tail -7 tmp$$ | xargs echo         # max.
    137083 137097 137247 137295 137306 137321 137433
Not quadratic.

For a random data

    $ N=10000; src/random.awk $N | Debug/Sort -N $N -haV 3 -r 1 -L 1 -D 1
    arguments : -N 10000 -haV 3 -r 1 -L 1 -D 1
    qsort(3)       usec = 6518 call = 0    compare = 120485 copy = 0
    qsort_hole()   usec = 4021 call = 6980 compare = 151737 copy = 65545
    hybrid_array() usec = 4279 call = 5742 compare = 150613 copy = 72908





***
[up] :  
[Prev] :  
[Next] : [Asymmetric search](https://github.com/leorge/qmisort/wiki/Asymmetric-search)  