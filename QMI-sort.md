[**Rewriting now**]  
It is said that
[insertion sort](https://en.wikipedia.org/wiki/Insertion_sort)
is relatively efficient for small array,
and often is used as a part of hybrid sorting.  

    $ src/psort.sh `seq 4 3 64`
![psort64](https://github.com/leorge/qmisort/wiki/images/psort64.png)  
[data](https://github.com/leorge/qmisort/wiki/text/psort64)  

    $ src/psort.sh `seq 4 24`
![psort24](https://github.com/leorge/qmisort/wiki/images/psort24.png)  
[data](https://github.com/leorge/qmisort/wiki/text/psort24)  

    $ l=6; N=`echo $l*1024 | bc`; src/random.awk $N |
    > Debug/Sort -N $N -P M -l $l -y i -V 2 |
    > grep 'start.*insert' | wc
       1024   14336   88064
![merge_hybrid](https://github.com/leorge/qmisort/wiki/images/merge_hybrid.png)  
[data](https://github.com/leorge/qmisort/wiki/text/merge_hybrid)  
![QMI16](https://github.com/leorge/qmisort/wiki/images/qmi16.png)  
[data](https://github.com/leorge/qmisort/wiki/text/qmi16)  
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Prev] : [Choice of pivot](https://github.com/leorge/qmisort/wiki/Choice-of-pivot)  
[Next] : [Stable sort](https://github.com/leorge/qmisort/wiki/Stable-sort)  
