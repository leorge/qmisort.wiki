[**Rewriting now**]  
There is a need to examine the threshold to switch algorithm from quicksort to merge sort.
The following charts exhibit relative performance of hybrid quicksort.
Line of quick_hybrid() shows the effect of hybrid sort.
Y axis is relative elapsed time
where the average of qsort_hole() is 1.

![Lopt21_16](https://github.com/leorge/qmisort/wiki/images/Lopt21_16.png)  
At the right end,
quick_hybrid() converge to merge_pointer()
because if the threshold equals to N then quicksort is skipped.
merge_pointer() is slow if amount of array exceeds the cache memory,
thus the right end of quick_hybrid() rises.

If the size of element is large,
the [indirect sort](https://github.com/leorge/qmisort/wiki/Indirect-sort)
is faster than the array sort.
![Lopt21_512](https://github.com/leorge/qmisort/wiki/images/Lopt21_512.png)  
At the right end,
line of quick_hybrid() does not rise,
and the bottom of curve is disappeared.

Therefore, the line should be observed under the condition that
quick_hole() and merge_pointer() are not so different as below.  
![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
![Lopt18_256](https://github.com/leorge/qmisort/wiki/images/Lopt18_256.png)  
![Lopt21_256](https://github.com/leorge/qmisort/wiki/images/Lopt21_256.png)  
In every charts, 2^11 up to 2^15 is the range of bottom.
I decided the default value of threshold to **2^13=8192** elements.
However, I think that the threshold should depends on N.

Data and other charts are below.  
N are 15, 18 and 21.
Sizes of element are 16, 32, 64, 128, 256 and 512 bytes.  

Data of 16 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_16),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_16),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_16).  
![Lopt15_16](https://github.com/leorge/qmisort/wiki/images/Lopt15_16.png)  
![Lopt18_16](https://github.com/leorge/qmisort/wiki/images/Lopt18_16.png)  
![Lopt21_16](https://github.com/leorge/qmisort/wiki/images/Lopt21_16.png)  

Data of 32 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_32),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_32),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_32).  
![Lopt15_32](https://github.com/leorge/qmisort/wiki/images/Lopt15_32.png)  
![Lopt18_32](https://github.com/leorge/qmisort/wiki/images/Lopt18_32.png)  
![Lopt21_32](https://github.com/leorge/qmisort/wiki/images/Lopt21_32.png)  

Data of 64 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_64),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_64),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_64).  
![Lopt15_64](https://github.com/leorge/qmisort/wiki/images/Lopt15_64.png)  
![Lopt18_64](https://github.com/leorge/qmisort/wiki/images/Lopt18_64.png)  
![Lopt21_64](https://github.com/leorge/qmisort/wiki/images/Lopt21_64.png)  

Data of 128 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_128),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_128),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_128).  
![Lopt15_128](https://github.com/leorge/qmisort/wiki/images/Lopt15_128.png)  
![Lopt18_128](https://github.com/leorge/qmisort/wiki/images/Lopt18_128.png)  
![Lopt21_128](https://github.com/leorge/qmisort/wiki/images/Lopt21_128.png)  

Data of 256 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_256),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_256),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_256).  
![Lopt15_256](https://github.com/leorge/qmisort/wiki/images/Lopt15_256.png)  
![Lopt18_256](https://github.com/leorge/qmisort/wiki/images/Lopt18_256.png)  
![Lopt21_256](https://github.com/leorge/qmisort/wiki/images/Lopt21_256.png)  

Data of 512 bytes/element :
[N=2^15](https://github.com/leorge/qmisort/wiki/text/Lopt15_512),
[N=2^18](https://github.com/leorge/qmisort/wiki/text/Lopt18_512),
[N=2^21](https://github.com/leorge/qmisort/wiki/text/Lopt21_512).  
![Lopt15_512](https://github.com/leorge/qmisort/wiki/images/Lopt15_512.png)  
![Lopt18_512](https://github.com/leorge/qmisort/wiki/images/Lopt18_512.png)  
![Lopt21_512](https://github.com/leorge/qmisort/wiki/images/Lopt21_512.png)  
More investigation is required in various conditions such as memory, CPU, CPU cache and so on.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Hybrid sort](https://github.com/leorge/qmisort/wiki/Hybrid-sort)  
[Next] : [QMI sort](https://github.com/leorge/qmisort/wiki/QMI-sort)  