If one element is chosen as a pivot at random,
sorted data is sometimes worst data.
Because if a random number is **p** in [0.0, 1.0),
the first element is chosen if N is less than 1/p when p\<0.5,
the last element is chosen if N is less than 1/(1-p) when p>0.5.
For example,
if p=0.01 or 0.09 and N<100 then the first or last element is chosen and becomes a pivot.
This is not a rare case.

The following test gets the comparisons with sorted **N** data **N times**.

    $ N=10000; src/sorted.awk $N > data    # output 0000 to 9999
    $ Debug/Sort -N $N -R $N -aV r -r 1 -L 1 -D 1 data > depth1
-R $N repeat test N times  
-V r chooses an element as a pivot at random.  
-r 1 generates a random number once (until depth of recursive call is 1).  
-L 1 while N>1: entire quick sort  
Data is [here](https://github.com/leorge/qmisort/wiki/text/depth1)  

    $ head -5 depth1
    arguments : -N 10000 -R 10000 -aV r -r 1 -L 1 -D 1 data
    qsort(3)       usec = 1503   call = 0    compare = 64608    copy = 0
    hybrid_array() usec = 3375   call = 6317 compare = 128460   copy = 22633
    hybrid_array() usec = 2997   call = 7075 compare = 158515   copy = 24149
    hybrid_array() usec = 2496   call = 5658 compare = 120237   copy = 22632
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    29205092 31951132 40756930 41044030 44806950 49995000 49995000
49995000 comparisons means that the random number is less than 0.00001
and the first element is chosen as a pivot.

    $ Debug/Sort -N $N -hD 1 data
    arguments : -N 10000 -hD 1
    qsort(3)     usec = 1967   call = 0    compare = 64608    copy = 0
    qsort_hole() usec = 693923 call = 9999 compare = 49995000 copy = 19998
Pivot of qsort_hole() is the last element,
and compares 49995000 times in sorted data as above.

The reason is AND of below.  

1. A random number is reused.
1. One element is chosen as a pivot.

Therefore, there is 2 way to solve this problem.
One is to generate a random number in every choice of pivot,
and another way is to choose a median of plural elements.

    $ Debug/Sort -N $N -R $N -aV r -r $N -L 1 -D 1 data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    186219 186444 187286 190944 191663 196105 196598
-r $N generates random numbers until depth of recursive call is $N.
$N is unreachable.  
It is impossible to generate a intentional data to make the worst case.
However, random function may be expensive.

    $ Debug/Sort -N $N -R $N -aV 3 -r 1 -L 1 -D 1 data |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    139162 139162 139166 139166 139166 139166 139166
-V 3 chooses a median of random 3 elements.
The first element is at p\*(N/3) in the list,
here p is a random number [0,1).
Distance between elements are N/3.

If a random number is reused,
it is possible to generate a intentional data to make the worst case.
The script supposes a certain random number such as 0.0 or 0.5,
and generates data closely like a script quickx.pl.
The probability to match the supposed random number and actual random number is 3/N.
However,
if random numbers are generated until several depth of recursive call,
the probability becomes nearly to 0,
and random function is not expensive.






