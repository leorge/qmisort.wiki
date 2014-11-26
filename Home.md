Welcome to the qmisort wiki!

I devised an algorithm to make conventional quicksort faster.  
The conventional swapping method require three times of copies to exchange two elements. I devised a hole method that move one element by one copying. As a result, the copy number of times decreased in about 2/3.  
I devised a log2 selection method that pick up log2(N) elements, and choose the median element as a pivot where a number of element is N. In most cases while N is big, this method can get a good pivot.  
When N becomes small, sorting algorithm is switched to a double index merge sort I devised, because merge sort is hardly depend on data sequence. Space complexity of the hybrid algorithm is smaller than O(N).  
When N becomes 16 or less, an array index can be stored in a nibble, and 16 nibbles can be stored in a 64 bit unsigned long integer. I devised a nibble insertion sort to insert a new nibble in one statement.  
The following code is a pseudo-code of quicksort with hole method, instead of swapping method written in  [wiki](http://en.wikipedia.org/wiki/Quicksort).  

    quicksort(A, i, k)  
        if i < k  
            p := partition(A, i, k)  
            quicksort(A, i, p - 1)  
            quicksort(A, p + 1, k)  

    partition(array, left, right)  
        hole := choosePivot(Array, left, right)  
        pivot := array[hole]        // dig a hole  
        array[hole] := array[right]  
        hole := right               // move the hole  
        while left < hole  
            if array[left] >= pivot  
                array[hole] := array[left]  
                hole := left  
                while right > hole  
                    if array[right] < pivot  
                        array[hole] := array[right]  
                        hole := right  
                    right := right - 1  
            left := left + 1  
        array[hole] := pivot        // bury the hole  
        return hole`

[More ...](https://sites.google.com/site/qmisort)