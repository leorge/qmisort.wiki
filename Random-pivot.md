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

***
[up] : [Abstract](https://github.com/leorge/qmisort/wiki/Abstract)  