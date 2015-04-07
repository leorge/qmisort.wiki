[**This page will be deleted**]  
Nが異なると処理時間の比も異なるので、アルゴリズムAがＢより何%速いとは言えない。

input means data sequence.
[Calc.ods](https://github.com/leorge/qmisort/wiki/Calc.ods)  
[Drive](https://drive.google.com/open?id=15AdEfMsRsh7SrTfD06YKe-TNysMmW_9XcJ4Z9kz9YuQ&authuser=0)  
Column positions of the following results are adjusted.  

    $ for N in 2000000 4000000 8000000; do
    >     src/random.awk $N | Debug/Sort -N $N -2mMjaV 1 -P j -X j
    > echo ""; done
    arguments : -N 2000000 -2mMjaV 1 -P j -X j
    qsort(3)       usec = 1174709  call = 0        compare = 39348794   copy = 0
    qsort_log2()   usec = 1255528  call = 1247714  compare = 42734338   copy = 22482945
    merge_sort()   usec = 1417852  call = 1999999  compare = 39348794   copy = 41348793
    imerge_sort()  usec = 1534599  call = 1999999  compare = 39348794   copy = 2000010
    mi_isort()     usec = 1583658  call = 262143   compare = 39255005   copy = 2000010
    array_sort()   usec = 1282934  call = 2000231  compare = 40177700   copy = 9356834

    arguments : -N 4000000 -2mMjaV 1 -P j -X j
    qsort(3)       usec = 2508656  call = 0        compare = 82697953   copy = 0
    qsort_log2()   usec = 2643495  call = 2494855  compare = 89194153   copy = 47002160
    merge_sort()   usec = 2916962  call = 3999999  compare = 82697952   copy = 86697951
    imerge_sort()  usec = 3380108  call = 3999999  compare = 82697952   copy = 4000016
    mi_isort()     usec = 3452127  call = 524287   compare = 82513033   copy = 4000016
    array_sort()   usec = 2639200  call = 4000322  compare = 84020233   copy = 19463691

    arguments : -N 8000000 -2mMjaV 1 -P j -X j
    qsort(3)       usec = 5236423  call = 0        compare = 173392655  copy = 0
    qsort_log2()   usec = 5555967  call = 4990941  compare = 186628457  copy = 97972463
    merge_sort()   usec = 6161658  call = 7999999  compare = 173392657  copy = 181392656
    imerge_sort()  usec = 7458019  call = 7999999  compare = 173392657  copy = 8000017
    mi_isort()     usec = 7526718  call = 1048575  compare = 173024544  copy = 8000017
    array_sort()   usec = 5370384  call = 8000481  compare = 176025830  copy = 40336100
**qsort(3)** calls GNU C library.
Therefore call and copy are uncountable.
qsort(3),
[**merge_sort()**](https://github.com/leorge/qmisort/blob/master/merge_sort.c) and
[**imerge_sort()**](https://github.com/leorge/qmisort/blob/master/imerge_sort.c)
are merge sort.
Number of comparisons of them are approximately equal,
and less than
[**qsort_log2()**](https://github.com/leorge/qmisort/blob/master/qsort_log2.c).
[**mi_isort()**](https://github.com/leorge/qmisort/blob/master/merge_insert.c)
is a hybrid sorting of merge sort and insertion sort,
and is the least comparisons.
imerge_sort() and mi_isort() are index sorting.
Therefore copies are nearly qual to **N**,
because elements are moved by **cyclic permutation**.
[**array_sort()**](https://github.com/leorge/qmisort/blob/master/array_sort.c)
is a hybrid sorting of Quicksort, merge sort and insertion sort.
Copies of it is less than half of qsort_log2(),
because Quicksort in array_sort() is an array sorting and others are index sorting.
Copies of qsort_log2() is half of comparisons,
because probability of copy or not is about **0.5**.
Copies of merge_sort() is greater than comparisons,
because when a sub-array is empty,
another sub-array is copied with no comparison.
As a result, copies of qsort_log2() is roughly half of merge_sort().  
qsort(3) seems to be the fastest.
However, other functions waste time to generate several information to debug.
Therefore, accurate time should be measured by Release build program.  
