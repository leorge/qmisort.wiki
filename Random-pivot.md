[**deleting now**]  

The following test displays the largest number of comparison in depth 1 to 10 for
several data sequences.

    $ N=1000; for a in random.awk sorted.awk hole_middle.pl valley.awk; do
    >     src/$a $N > data
    >     for D in `seq 1 10`; do
    >         Debug/Sort -N $N -R $N -rC r -l 1 -D $D -V 1 data |
    >         awk 'NR>2{print $10}' | sort -n | tail -1
    >     done | xargs echo; done
    13722  13656  13523  13651  14054 14347 14578 14405 13768 14132
    8977   9870   10546  11420  11431 11499 11916 11897 12447 12632
    499500 413140 177437 176493 13390 12953 13845 13217 13449 13231
    83203  132061 99783  96764  48058 42036 26940 24973 22399 16761
The depth 10 appears enough to randomize.

The following test examines quick_random() for various data sequences.

    $ N=100000; for s in n111.awk n11n.awk n1n1.awk n1nn.awk nn11.awk nn1n.awk \
    > nnn1.awk nnnn.awk random.awk sorted.awk reverse.awk median3.awk middle.pl \
    > hole_middle.pl valley.awk; do src/$s $N |
    > Debug/Sort -N $N -rC r -l 1 -D 10 -V 1 | tail -1 |
    > awk -v s=$s 'BEGIN{OFS="\t"}{$1=s;print}' ; done
    n111.awk       usec = 1628   call = 1     compare = 99999   copy = 4
    n11n.awk       usec = 4865   call = 17    compare = 325113  copy = 68
    n1n1.awk       usec = 3356   call = 3     compare = 199996  copy = 50012
    n1nn.awk       usec = 3748   call = 2     compare = 199996  copy = 9
    nn11.awk       usec = 5367   call = 4     compare = 299993  copy = 100013
    nn1n.awk       usec = 1271   call = 2     compare = 100000  copy = 10
    nnn1.awk       usec = 2544   call = 2     compare = 177345  copy = 10
    nnnn.awk       usec = 1339   call = 1     compare = 99999   copy = 4
    random.awk     usec = 57099  call = 62845 compare = 2086929 copy = 868052
    sorted.awk     usec = 32076  call = 59123 compare = 1770365 copy = 218296
    reverse.awk    usec = 35515  call = 65052 compare = 1742474 copy = 340900
    median3.awk    usec = 36407  call = 71538 compare = 1781506 copy = 263107
    middle.pl      usec = 54430  call = 66191 compare = 2695916 copy = 611710
    hole_middle.pl usec = 49177  call = 65324 compare = 2308003 copy = 606782
    valley.awk     usec = 100456 call = 60088 compare = 5629116 copy = 803424
The number of comparisons for repeated data are less than other data sequeces.
The valley data is large,
thus the depth 10 is not enough.  
***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  