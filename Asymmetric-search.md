Time complexity of
[qsort_hole()](https://github.com/leorge/qmisort/blob/master/qsort_hole.c)
in the [previous page](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
is quadratic to various data sequence.
Sorted data or sorted data in reverse order is one of them.

    $ for N in 1000 2000 3000; do seq -w 1 $N | Debug/Sort -N $N -lV 1; done |
    > tee tmp$$
    arguments : -N 1000 -lV 1
    qsort(3)     usec = 305   call = 0    compare = 4932    copy = 0
    qsort_hole() usec = 8215  call = 999  compare = 499500  copy = 1998
    arguments : -N 2000 -lV 1
    qsort(3)     usec = 360   call = 0    compare = 10864   copy = 0
    qsort_hole() usec = 26987 call = 1999 compare = 1999000 copy = 3998
    arguments : -N 3000 -lV 1
    qsort(3)     usec = 501   call = 0    compare = 16828   copy = 0
    qsort_hole() usec = 71814 call = 2999 compare = 4498500 copy = 5998
Choice of a pivot at **random** resolve the issue.
It is not expensive if the use of randomise function is limited in the depth of recursive call.  

    pivot = a[left + (depth++ < CUTOFF ? random(right-left+1) : ((right-left)/2))];
If CUTOFF is 5, randomize function is called 31 (=1+2+4+8+16) times.

    $ N=3000; seq -w 1 $N | Debug/Sort -N $N -lrV 1 | tee tmp$$
    arguments : -N 3000 -lrV 1
    qsort(3)       usec = 616   call = 0    compare = 16828   copy = 0
    qsort_hole()   usec = 62133 call = 2999 compare = 4498500 copy = 5998
    qsort_random() usec = 645   call = 1708 compare = 33696   copy = 6416
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c)
 : Choose a pivot at random  

An issue of a few data can't be resolved by the choice of pivot.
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
First output block is for the [random data](https://github.com/leorge/qmisort/blob/master/random.awk).
Second is for the [same data](https://github.com/leorge/qmisort/blob/master/nnnn.awk).
Third is for the [zigzag data](https://github.com/leorge/qmisort/blob/master/n1n1.awk).

For the same data sequence,
watching continuous equal elements to exclude from partitioning is enough to avoid quadratic.  
Asymmetric search in nested loop resolve an issue of zigzag data sequence.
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
                cmp = compare(a[hi], pivot);  // return positive number
                if (cmp < 0) {    // a[i] is greater than the pivot
                    a[hole] = a[hi]; hole = hi;  // move a hole
                    eq = -1;  // reset
                }
                else if (cmp > 0) eq = -1;    // reset
                else if (eq < 0) eq = hi;     // first position of equal element
            }
        }
    }
    a[hole] = pivot;  // fill the final hole
Elements from hole to eq are excluded from partitioning if eq != -1.  

Inspection result: N=100000  
[same data](https://github.com/leorge/qmisort/blob/master/nnnn.awk) : n, n, ..., n  

    qsort(3)        usec = 18396  call = 0   compare = 815024   copy = 0
    qsort_random()  usec = 1380   call = 1   compare = 99999    copy = 4
[last is small](https://github.com/leorge/qmisort/blob/master/nnn1.awk) : n, n, ..., n, 1  

    qsort(3)        usec = 13194  call = 0   compare = 815040   copy = 0
    qsort_random()  usec = 2497   call = 2   compare = 156236   copy = 10
[few data](https://github.com/leorge/qmisort/blob/master/nn11.awk) : n, ..., n, 1, ..., 1  

    qsort(3)        usec = 12460  call = 0   compare = 815024   copy = 0
    qsort_random()  usec = 3327   call = 3   compare = 199996   copy = 100009
[first is big](https://github.com/leorge/qmisort/blob/master/n111.awk) : n, 1, 1, 1, ..., 1  

    qsort(3)        usec = 20091  call = 0   compare = 915007   copy = 0
    qsort_random()  usec = 1421   call = 1   compare = 99999    copy = 4
[first and last is big](https://github.com/leorge/qmisort/blob/master/n11n.awk) : n, 1, ..., 1, n  

    qsort(3)        usec = 14198  call = 0   compare = 915007   copy = 0
    qsort_random()  usec = 3132   call = 12  compare = 248022   copy = 48
[zigzag](https://github.com/leorge/qmisort/blob/master/n1n1.awk) : n, 1, n, 1, ..., n, 1  

    qsort(3)        usec = 18081  call = 0   compare = 1209216  copy = 0
    qsort_random()  usec = 3781   call = 3   compare = 199996   copy = 50012
qsort(3) : GNU C library.  
[qsort_random()](https://github.com/leorge/qmisort/blob/master/qsort_random.c) :
random or middle pivot quicksort.
When the depth of division reached to 6th, choice of pivot is changed from random to middle.
rand() is called 31(=1+2+4+8+16) times.
A heavy function is **not expensive** while recursion is shallow
and the function is out of loop.
***
[up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[Next] : [Intentional data](https://github.com/leorge/qmisort/wiki/Intentional-data)