Random choice of pivot makes quicksort **invulnerable** against malicious data sequence.
If every pivot is chosen at random,
it is impossible to make a malicious data.
However the rand(3) function,
used to generate a random number,
is [about 10 times slower](https://github.com/leorge/CmpFunc/wiki)
than a fixed point operation.
Thus, it is expensive.
I suggest to limit the randomization in 3 recursive depth,
then rand() is called up to 7 times: 1+2+4=7.
When the depth exceeds 3,
the random number should be reset to 0.5 for sorted data.

If the rand() is called once and the generated random number is reused,
sorted data make the worst time complexity in probability **1/N**.
The following commands repeats a test N times
and output the largest 7 numbers of comparisons.

    $ src/sorted.awk 12 | xargs echo    # example
    00 01 02 03 04 05 06 07 08 09 10 11
    $ N=10000; src/sorted.awk $N |
    > Debug/Sort -N $N -R $N -ruP $N -D 1 -V 1 | tee depth1 | head -5
    arguments : -N 10000 -R 10000 -ruP 10000 -D 1 -V 1
    qsort(3)       usec = 1797 call = 0    compare = 64608  copy = 0
    quick_random() usec = 4889 call = 7509 compare = 229743 copy = 30036
    quick_random() usec = 2818 call = 5593 compare = 122106 copy = 22372
    quick_random() usec = 3167 call = 6498 compare = 138064 copy = 25992
    $ # Get max. comparisons in the 10th field
    $ awk 'NR>2{print $10}' depth1 | sort -n | tail -7 | xargs echo
    24623003 26644252 26754123 26971468 27076786 29451966 49995000
> -R $N : Repeat the test N times  
-r : pivot is a random element with hole.  
-u : reuse a random number in Debug build program.  
-P $N : pivot is a random element.  
-D 1 : Recursive depth is 1, thus a random number is generated once.  
sort : linux command to sort lines of text files.
-n option compare according to string numerical value.  
tail : linux command to output the last part of files  
Awk script output the number of comparisons in quick_random()
at the 10th filed ($10) after the 2nd line (NR>2).
And the following commands output the largest 7 comparisons.  
Output file depth1 is [here](https://github.com/leorge/qmisort/wiki/text/depth1).  

The worst comparisons 49995000 (=N(N-1)/2) appeared once as expected.
In the worst case,
if the generated random number **p** is p\<1/(2N) or p>=1-1/(2N) in range [0, 1),
the first or last element is always chosen as a pivot.
And other worse numbers are also large,
because if a random number **p** is small or large enough,
the first/last element is chosen when N is decreased.
For example, p\<0.001 then the first element is chosen when N\<500.

The simplest solution is to reset the random number to **0.5** instead of reuse.

    $ N=10000; src/sorted.awk $N |
    > Debug/Sort -N $N -R $N -rP $N -D 1 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    123604 123604 123617 123617 123617 123617 123617
> -u option is omitted to reset the random number to 0.5.

The largest number of comparisons 123617 is between the least and median of depth1 above.  

    $ awk 'NR>2{print $10}' depth1 | sort -n |
    > awk 'NR==1 || NR==5000' | xargs echo
    113631 142095
However, this solution make another issue.
If the first random number is nearly 0.5,
the middle element is always chosen as a pivot.
Thus, a killer data to choose the middle element makes the worst time complexity
in probability 1/N.  

    $ src/hole_middle.pl 12 | xargs echo   # sample of killer data
    00 02 04 06 08 10 11 03 07 01 09 05
    $ N=1000; src/hole_middle.pl $N > middle  # generate a killer data
    $ Debug/Sort -N $N -rP $N -D 0 -V 1 middle    # -D 0 inhibits rand()
    arguments : -N 1000 -rP 1000 -D 0 -V 1 middle
    qsort(3)       usec = 656  call = 0   compare = 6684   copy = 0
    quick_random() usec = 7030 call = 999 compare = 499500 copy = 2997
    $ Debug/Sort -N $N -R $N -rP $N -D 1 -V 1 middle |  # rand() once
    > awk 'NR>2{print $10}' | sort -n | tail -7 | xargs echo
    461692 461692 465484 465484 477201 477201 499500
> [hole_middle.pl](https://github.com/leorge/qmisort/blob/master/hole_middle.pl) :
perl scritp to generate a killer data.

When **-D 0** option inhibits randomization,
the number of comparisons is the worst: 499500=N(N-1)/2.
When a random number is generated once by **-D 1** option,
499500 appeared once in probability 1/N.  
In general, while a single element is chosen as a pivot,
and the depth of recursion is **d** to randomize,
the probability of the worst case is **(1/N)^d**.  

    $ N=100; src/hole_middle.pl $N | tee mid100 |   # small N
    $ Debug/Sort -N $N -rP $N -D 2 -V 1 -R 10000 |
    > awk 'NR>2{print $10}' | sort -n | tail | xargs echo
    3782 3922 3922 3922 3928 4076 4375 4853 4853 4950
    $ Debug/Sort -N $N -rP $N -D 3 -V 1 -R 1000000 mid100 |
    > awk 'NR>2{print $10}' | sort -n | tail | xargs echo
    4567 4568 4758 4758 4758 4853 4853 4853 4853 4950
The worst number of comparisons 4950 appeared once as expected:
-D 2 option requires -R 10000,
and -D 3 option requires -R 1000000 when N=100.
Thus, -D 3 option is enough to make quicksort **invulnerable**.

    $ N=1000; src/hole_middle.pl $N > middle  # generate again
    $ Debug/Sort -N $N -R $N -rP $N -D 3 -V 1 middle |
    > awk 'NR>2{print $10}' | sort -n | nl | grep -e '^ *[0-9]00'
       100      9610
       200      9837
       300      9973
       400      10109
       500      10266
       600      10401
       700      10586
       800      10848
       900      11329
      1000      320835
The worst data is not 499500.
However, 320835 is more than 30 times of 50 percentile.
More than 99 percentile is below.

    $ Debug/Sort -N $N -R $N -rP $N -D 3 -V 1 middle |
    > awk 'NR>2{print $10}' | sort -n | tail -10 | xargs echo
    53465 53514 71306 95558 95582 126009 143984 159971 188442 203882
Depth 3 is not enough to shuffle data.
The following list is a sample of shuffling.

    $ shuf middle | Debug/Sort -N $N -R $N -rP $N -D 3 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -10 | xargs echo
    12793 12900 12914 13070 13104 13277 13309 13318 13503 13803
However, the shuffling pickup a random element N-1 times,
thus it is the most expensive.  
Randomization in every recursive calls is not expensive than the shuffling as below.

    $ for N in 100 1000 10000 100000 1000000; do src/random.awk $N |
    > Debug/Sort -N $N -rP $N -D 3 -V 1; done | grep quick_random
    quick_random() usec = 34     call = 58     compare = 797      copy = 382
    quick_random() usec = 374    call = 630    compare = 10913    copy = 5666
    quick_random() usec = 4879   call = 6280   compare = 160461   copy = 72023
    quick_random() usec = 59568  call = 62817  compare = 1997775  copy = 877194
    quick_random() usec = 686256 call = 628761 compare = 24816168 copy = 10262942
The number of calls is about 0.6N.


This issue is resolved by the choice of the median of several elements as a pivot.



    $ N=1000; src/hole_middle.pl $N | tee middle |
    > Debug/Sort -N $N -R $N -rP $N -D 1 -V 1 |
    > awk 'NR>2{print $10}' | sort -n | tail -10 | xargs echo
    455321 455321 461692 461692 461692 465484 477201 477201 477201 499500
    $ Debug/Sort -N $N -R $N -rP 8,$N -D 1 -V 1 middle |
    > awk 'NR>2{print $10}' | sort -n | tail -10 | xargs echo
    11982 11982 11982 12015 12015 12015 12015 12015 12074 12074
> -R $N : repeat the test N times.  
-D 1 : generate a random number once.

The difference of commands above is -P option.
For example, the following list show the worst numbers of comparisons
against the malicious data for the choice of a random and middle element.
The 1st command choose a random element once and thereafter middle element.
The 2nd command choose the median of 3 elements at random once
and thereafter choose at the position N/4, 2N/4, 3N/4.
The 1st value of -P option is a threshold to choose the middle element as a pivot,
and the 2nd value is a threshold to choose the median of 3 elements.
Thus the 1st command choose a random element at first,
and the middle element is chosen in sub-arrays.
The 2nd command choose the median of 3 elements until N <= 8.
At first, the 2nd element is chosen in the range [3N/8, 5N/8),
and the distances between elements are N/4.
In sub-partitions, a pivot is the median of elements at N/4, 2N/4, 3N/4.


***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Malicious data](https://github.com/leorge/qmisort/wiki/Malicious-data)  
[Next] : [Median](https://github.com/leorge/qmisort/wiki/Median)  