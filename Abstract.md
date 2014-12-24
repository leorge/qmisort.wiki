I have devised an algorithm to make conventional quicksort faster.  
The conventional swap needs three copies to exchange two elements. I have devised a [hole](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps) method that move one element bye one copying. As a result, the copies decreased in about 2/3.  
I have devised a log2 selection that picks up random log2(N) elements, and chooses a median element as a pivot where an array is N elements. In most cases while N is big, this method can get a good pivot and escape from bad case.  
When N becomes small, sorting algorithm is switched to a double index merge sort I have devised, because merge sort is hardly depend on data sequence. Space complexity of the hybrid algorithm is smaller than O(N).  
When N becomes 16 or less, array index can be stored in a nibble, and 16 nibbles can be stored in a 64 bit unsigned long integer. I have devised a nibble insertion sort to insert a new nibble in one statement.  

The following is a pseudo-code instead of [wikipedia](https://en.wikipedia.org/wiki/Quicksort#Algorithm).  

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
                    if array[right] < pivot   // asymmetric comparison  
                        array[hole] := array[right]  
                        hole := right  
                    right := right - 1  
            left := left + 1  
        array[hole] := pivot        // bury the hole  
        return hole

***
[Up] : [Home](https://github.com/leorge/qmisort/wiki)  
[Next] : [Hole instead of swaps](https://github.com/leorge/qmisort/wiki/Hole-instead-of-swaps)  
[How to build](https://sites.google.com/site/qmisort/qmisort/ubuntu)