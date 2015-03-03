Time complexity of
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c)
in the [previous page](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
is quadratic for various input.
Sorted data or sorted data in reverse order is one of them.

    $ for N in 1000 2000 3000; do seq -w 1 $N | Debug/Sort -N $N -lV 1; done
    arguments : -N 1000 -lV 1
    qsort(3)     usec = 305   call = 0    compare = 4932    copy = 0
    qsort_hole() usec = 8215  call = 999  compare = 499500  copy = 1998
    arguments : -N 2000 -lV 1
    qsort(3)     usec = 360   call = 0    compare = 10864   copy = 0
    qsort_hole() usec = 26987 call = 1999 compare = 1999000 copy = 3998
    arguments : -N 3000 -lV 1
    qsort(3)     usec = 501   call = 0    compare = 16828   copy = 0
    qsort_hole() usec = 71814 call = 2999 compare = 4498500 copy = 5998
seq : linux command to print a sequence of numbers. 
-w option equalize width by padding with leading zeroes.  
Choice of another element as a pivot solve the issue.
For example, middle, median-of-3, random etc., except the first element.
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c)
choose at random.
Random function is not expensive if the use of random is limited in the depth of recursive call.  

    pivot = a[left + (depth++ < CUTOFF ? random(right-left+1) : ((right-left)/2))];
If CUTOFF is 5, random function is called 31 (=1+2+4+8+16) times.

    $ N=3000; seq -w 1 $N | Debug/Sort -N $N -lrV 1 | tee tmp$$
    arguments : -N 3000 -lrV 1
    qsort(3)       usec = 616   call = 0    compare = 16828   copy = 0
    qsort_hole()   usec = 62133 call = 2999 compare = 4498500 copy = 5998
    qsort_random() usec = 645   call = 1708 compare = 33696   copy = 6416
An issue of repeated input can't be solved by the choice of pivot.
For example, the same data (n,n,n,...), zigzag data(n,1,n,1,...).

    $ N=10000; for a in random nnnn n1n1; do
    > src/$a.awk $N | Debug/Sort -N $N -lV 1; echo ""; done
    arguments : -N 10000 -lV 1
    qsort(3)     usec = 3734   call = 0    compare = 120582   copy = 0
    qsort_hole() usec = 4158   call = 6955 compare = 163561   copy = 65029

    arguments : -N 10000 -lV 1
    qsort(3)     usec = 1769   call = 0    compare = 64608    copy = 0
    qsort_hole() usec = 695528 call = 9999 compare = 49995000 copy = 19998

    arguments : -N 10000 -lV 1
    qsort(3)     usec = 2643   call = 0    compare = 96164    copy = 0
    qsort_hole() usec = 502541 call = 7500 compare = 37502499 copy = 17500
First block is for the [random data](https://github.com/leorge/qmisort/blob/master/random.awk).
Second is for the [same data](https://github.com/leorge/qmisort/blob/master/nnnn.awk).
Third is for the [zigzag data](https://github.com/leorge/qmisort/blob/master/n1n1.awk).  

Against the same data input,
[3-way partitioning](http://algs4.cs.princeton.edu/23quicksort/Quick3way.java.html)
is a solution that divide a partition to less, equal and greater elements by the following code.

    while (i <= gt) {
        int cmp = a[i].compareTo(v);
        if      (cmp < 0) exch(a, lt++, i++);
        else if (cmp > 0) exch(a, i, gt--);
        else              i++;
    }
However, this way exchange most of elements.
**Watching continuous equal elements** to exclude from partitioning is enough to avoid quadratic.  
**Asymmetric** search in nested loop solve an issue of zigzag data input.
Outer loop search forward a greater or equal element,
and inner loop search backward a less element.

    hole = left + (depth++ < CUTOFF ? random(right-left+1) : ((right-left)/2));
    pivot = a[hole];        // Save an element as a pivot
    a[hole] = a[right]; hole = right;   // dig a hole at the last position
    hi = hole - 1;          // Initialize for inner loop
    eq = -1;                // Initialize continuous equal element
    for (lo = left; lo < hole; lo++) {  // search forward
        if (a[lo] >= pivot) {   // a greater or equal element
            a[hole] = a[lo]; hole = lo; // move a hole
            for (; hi > hole; hi--) {   // search a less element
                cmp = compare(a[hi], pivot);
                if (cmp < 0) {    // a[i] is less than the pivot
                    a[hole] = a[hi]; hole = hi;  // move a hole
                    eq = -1;  // reset
                }
                else if (cmp > 0) eq = -1;   // reset
                else if (eq < 0) eq = hi;    // first position of equal element
            }
        }
    }
    a[hole] = pivot;  // fill the final hole
Exclude qual elements [hole..eq] from partitioning if eq != -1.  

Examine several repeated input.  
[same data](https://github.com/leorge/qmisort/blob/master/nnnn.awk) : n, n, ..., n  

    $ N=10000; src/nnnn.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 2320   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 707869 call = 9999 compare = 49995000 copy = 19998
    qsort_random() usec = 170    call = 1    compare = 9999     copy = 4
[zigzag](https://github.com/leorge/qmisort/blob/master/n1n1.awk) : n, 1, n, 1, ..., n, 1  

    $ N=10000; src/n1n1.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 5851   call = 0    compare = 96164    copy = 0
    qsort_hole()   usec = 549617 call = 7500 compare = 37502499 copy = 17500
    qsort_random() usec = 389    call = 3    compare = 19996    copy = 5012
[half & half](https://github.com/leorge/qmisort/blob/master/nn11.awk) : n,.., n, 1,.., 1

    $ N=10000; src/nn11.awk $N | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 2423   call = 0    compare = 64608    copy = 0
    qsort_hole()   usec = 694327 call = 9999 compare = 49995000 copy = 24998
    qsort_random() usec = 533    call = 3    compare = 19996    copy = 10009
Shuffle :

    $ N=10000; src/nn11.awk $N | shuf | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3633   call = 0    compare = 94818    copy = 0
    qsort_hole()   usec = 557737 call = 8744 compare = 37474224 copy = 20000
    qsort_random() usec = 1393   call = 6    compare = 49966    copy = 5041
shuf : linux command generate random permutations  

Shuffle 3 data : 11111, 55555 and 99999

    $ N=10000; for i in `seq 1 $N`; do echo 11111; echo 55555; echo 99999; done |
    > shuf | Debug/Sort -N $N -lrV 1
    arguments : -N 10000 -lrV 1
    qsort(3)       usec = 3282   call = 0    compare = 104204   copy = 0
    qsort_hole()   usec = 259467 call = 8894 compare = 18141072 copy = 23304
    qsort_random() usec = 757    call = 5    compare = 26667    copy = 7773
All of comparisons of qsort_random() for repeated input is less than qsort(3).  
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Intentional data](https://github.com/leorge/qmisort/wiki/Intentional-data)