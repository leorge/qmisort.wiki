I have devised an algorithm to make conventional quicksort faster.  
The conventional swap needs three copies to exchange two elements.
I have devised a [hole](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)
method that move one element bye one copying.
As a result, the copies decreased in about 2/3.  
I have devised a log2 selection that picks up random log2(N) elements,
and chooses a median element as a pivot where an array is N elements.
In most cases while N is big, this method can get a good pivot and escape from bad case.  
When N becomes small,
sorting algorithm is changed to a double index merge sort,
because merge sort is hardly depend on data sequence.
Space complexity of the hybrid algorithm is smaller than O(N).  
When N becomes 16 or less,
merge sort is changed to insertion sort.
***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  