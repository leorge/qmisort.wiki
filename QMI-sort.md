[**Editing now**]  
The number of comparisons in merge sort for random data is
a bit less than for the worst data,
and the time complexity is not a problem if N is small.
Therefore another algorithm may be better than merge sort for small data set.
It is worth to examine several algorithms.  
Merge sort is indirect sort in this project,
thus they are compared as a indirect sort as below.

    $ N=24; src/random.awk $N | Debug/Sort -N $N -I mqiabLhHBTrC -V 1
    arguments : -N 24 -I mqiabLhHBTrC -V 1
    qsort(3)         usec = 10 call = 0  compare = 82  copy = 0
    merge_pointer(*) usec = 7  call = 23 compare = 82  copy = 27
    quick_pmiddle(*) usec = 7  call = 15 compare = 83  copy = 26
    insert_linear(*) usec = 5  call = 23 compare = 133 copy = 27
    ai_sort(*)       usec = 5  call = 23 compare = 117 copy = 27
    insert_binary(*) usec = 5  call = 23 compare = 75  copy = 26
    shell_sort(*)    usec = 5  call = 85 compare = 120 copy = 25
    heap_top(*)      usec = 8  call = 47 compare = 158 copy = 25
    heap_bottom(*)   usec = 7  call = 36 compare = 154 copy = 25
    bubble_sort(*)   usec = 10 call = 15 compare = 228 copy = 27
    cocktail_sort(*) usec = 7  call = 12 compare = 175 copy = 27
    rabbit_sort(*)   usec = 9  call = 13 compare = 194 copy = 26
    comb_sort(*)     usec = 8  call = 16 compare = 254 copy = 26
> -I : Indirect sort. Thus, copies are near to N.
call is loops corresponds to recursive calls.  
[merge_pointer](https://github.com/leorge/qmisort/blob/master/merge_sort.c) :
merge sort called by **-I m** option.  
[quick_pmiddle](https://github.com/leorge/qmisort/blob/master/quick_middle.c) :
quicksort called by **-I q** option.  
[insert_linear](https://github.com/leorge/qmisort/blob/master/insert_sort.c) : 
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort)
with linear search called by **-I i** option.  
ai_sort : accelerated insertion sort as below called by **-I a** option.  
insert_binary : insertion sort with binary search called by **-I b** option.  
shell_sort : 
[shell sort](https://en.wikipedia.org/wiki/Shell_sort) called by **-I L** option.
Gap size is reduced according to
[fibonacci sequence](https://en.wikipedia.org/wiki/Fibonacci_number).  
[heap_top](https://github.com/leorge/qmisort/blob/master/heap_sort.c) :
[heap sort](https://en.wikipedia.org/wiki/Heapsort) called by **-I h** option.
Initial heap is built up by top-down.  
heap_bottom : heap sort called by **-I H** option.
Initial heap is built up by bottom-up.  
[bubble_sort](https://github.com/leorge/qmisort/blob/master/bubble_sort.c) :
[bubble sort](https://en.wikipedia.org/wiki/Bubble_sort) called by **-I B** option.  
cocktail_sort : [cockTail sort](https://https://en.wikipedia.org/wiki/Cocktail_sort) called by **-I T** option.  
[Rabbit sort](https://github.com/leorge/qmisort/blob/master/rabbit_sort.c) :
variant of bi-directional bubble sort as below called by **-I r** option.  
comb_sort : [Comb sort](https://en.wikipedia.org/wiki/Comb_sort) called by **-I C** option.  

All of the numbers of copies are nearly N because of indirect sort.

There is 2 algorithms I invented;
rabbit sort and accelerated sort.  

[Rabbit sort](https://github.com/leorge/qmisort/blob/master/rabbit_sort.c)
is a variant of bi-directional bubble sort (cocktail [shaker] sort).
There are
[rabbits and turtles](https://en.wikipedia.org/wiki/Bubble_sort#Rabbits_and_turtles)
in bubble sort.
A great element iterates exchanging until a greater or equal element is found,
thus it moves sometimes the long distance like a rabbit.
In rabbit sort,
a rabbit skips lesser elements until a greater or equal element is found,
and then exchanges with the last lesser element.
Finally, the greatest rabbit stops at the last position.
The reverse direction begins with the element just before the last exchanged element.  
The following list exhibits a sample of rabbit_sort().

    $ src/random.awk 6 | Debug/Sort -I r -V 3
                 :
                 :
    rabbit_sort() start in ../src/rabbit_sort.c nmemb = 6 : 1 5 1 0 2 5
    Search a greater rabbit. nmemb = 6 : 1 5 1 0 2 5
    5 <--> 2
    Search a lesser  rabbit. nmemb = 4 : 1 2 1 0
    0 <--> 1
    Search a greater rabbit. nmemb = 3 : 2 1 1
    2 <--> 1
    Search a lesser  rabbit. nmemb = 2 : 1 1
    rabbit_sort() done. nmemb = 6 : 0 1 1 2 5 5
                 :
                 :
    rabbit_sort(*)	usec = 32	call = 4	compare = 11	copy = 5
The first rabbit is 1,
and soon is changed to the 2nd element 5.
It exchange with the 5th element 2 just before the next 5 in the last position.
Then the 2nd 5 becomes next rabbit and the search is done.
The array becomes to (1, 2, 1, 0, 5, 5).
Next search begins with 0 in the 4th position toward the first element.
The rabbit 0 is the least, thus it exchanges with the first element 1.
And so on.  
The numbers of calls and comparisons are reduced from bubble_sort(),
however not so different from cocktail_sort().


[Accelerated insertion sort](https://github.com/leorge/qmisort/blob/master/insert_sort.c)
reorders an array before linear insertion sort.
Reordering makes the insertion sort faster,
thus I named it an accelerator.
The accelerator has 2 pointers to the leftmost and rightmost elements.
2 elements are compared and exchanged if the right element is greater than the left element.
2 pointers advance toward the last element like comb sort.
If the right pointer went over the last position,
the position is reset to the middle of the left position and the last position.
Finally, the last 2 elements are compared,
and the greatest element goes to the last position.
The number of comparisons is N-1,
and the probability to exchange after comparison is 0.5.  
The following list exhibits behavior of the accelerator.

    $ src/random.awk 6 | Debug/Sort -I ia -V 2
                 :
                 :
    insert_linear(*) usec = 15 call = 5 compare = 12 copy = 8
    Start ai_sort(*) : Accelerated linear insertion sort.
    make_index(0x1cea0a0) at 0x1cea100 nmemb = 6 : 4 1 4 2 3 2
    ai_sort() start in ../src/insert_sort.c nmemb = 6 : 4 1 4 2 3 2
    ai_sort() swap 4 <--> 2
    ai_sort() swap 4 <--> 3
    insert_sort() start in ../src/insert_sort.c nmemb = 5 : 2 1 3 2 4
                 :
                 :
    ai_sort(*)       usec = 9  call = 5 compare = 10 copy = 8
Accelerator begins comparison with the first element 4 and last element 2,
then exchanges them.
The left pointer advanced to the element 1,
and the right pointer is reset to point the 4th element 2.
Next, the 3rd element 4 and the 5th element 3 are exchanged.
Finally, the array is changed to (2, 1, 3, 2, 4, 4) from (4, 1, 4, 2, 3, 2).
In insertion sort, a great element is a turtle and a less element is a rabbit.
The accelerator make some turtles to rabbits.

The following chart exhibits relative performance of indirect hybrid merge sort
to examine the cut-off number ***k*** to switch to another algorithm.
Y axis is normalized ***elapsed time* / *n*log(*n*)**,
where the value of merge_pointer() is 1.0 at *k*=20.  
![merge_hybrid](https://github.com/leorge/qmisort/wiki/images/merge_hybrid.png)  
> [data](https://github.com/leorge/qmisort/wiki/text/merge_hybrid).

N is 4096 times of ***k***,
because it is difficult to sum up short processing times exactly.
If N=*k*\*2^n,
merge sort divides the array to *k* elements and calls pointer sorts 2^n times.

    $ k=6; N=`echo $k*4096 | bc`; src/random.awk $N |
    > Debug/Sort -N $N -I M -l $k -y L -V 2 |
    > grep 'shell_sort.*start ' | tee tmp$$ | wc; head -3 tmp$$
       4096   57344  372736
    shell_sort() start in ../src/insert_sort.c nmemb = 6 : 18624 08424 01515 08782 21855 00373
    shell_sort() start in ../src/insert_sort.c nmemb = 6 : 01325 05845 03015 09121 05656 17278
    shell_sort() start in ../src/insert_sort.c nmemb = 6 : 21161 15479 11129 09014 05594 05410

> -I M : hybrid Merge sort.  
-l $k : cut-off number.  
-y L : sheLL sort like **-I L**.  
-V 2 : excludes the indexing and reordering time to reduce the processing time of merge sort.  
wc : linux command to print newline, word, and byte counts for each file

wc tells us that the number of lines in tmp$$ is 4096,
therefore shell_sort() is called 4096 times.
"nmemb = 6" means that every N for functions for small data set are 6.
Thus, total elapsed time is the sum of the processing time of merge sort
and 4096 times of functions for small data set.

In the chart,
the line of merge_pointer exhibits the case if algorithm is not changed when N is small.
Under of the line is better performance than merge_pointer,
and cross point is the cut-off number to switch algorithm.  
cross point of ai_sort, com_sort or step_sort is 30 up to 40.




Performance of linear insertion sort is the best when N\<14.  
Performance of merge_pointer() is almost entire merge sort,
thus the hybrid sort of indirect merge sort and linear insertion sort is better than entire merge sort.
Therefore, hybrid sort of quicksort,
indirect merge sort and linear insertion sort is the best combination for array sort.
I named it **QMI sort**.
I determined the cut-off number to 13.

The following chart exhibits relative performance of QMI sort.
Y axis is normalized **elapsed time / *n*log(*n*)**
where elapsed time of qsort_hole() at N=2^20=1M is 1.

![QMI16](https://github.com/leorge/qmisort/wiki/images/qmi16.png)  
> [merge_phybrid](https://github.com/leorge/qmisort/blob/master/merge_hybrid.c) :
indirect hybrid merge sort and linear insertion sort called by **-I M** option.  
[quick_phybrid](https://github.com/leorge/qmisort/blob/master/index_sort.c) :
indirect hybrid quicksort and merge sort and linear insertion sort called by **-I Q** option.  
> [data](https://github.com/leorge/qmisort/wiki/text/qmi).  

![QMI256](https://github.com/leorge/qmisort/wiki/images/qmi256.png)  
QMI sort is the fastest in practical element size.
If 512 bytes/element merge_phybrid() is the fastest.  
![QMI512](https://github.com/leorge/qmisort/wiki/images/qmi512.png)  

Parallelization is the next step,
however C language doesn't support it,
and it depends on library or lower level.
Thus, here is the goal of this project.  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Threshold](https://github.com/leorge/qmisort/wiki/Threshold)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  