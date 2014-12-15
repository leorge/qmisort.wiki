[Writing now...]  

The conventional swap needs three copies to exchange two elements.
The operation is  t <-- a, a <-- b, b <-- t.
I think this is a waste of time and space.
So I suggest hole method instead of swapping method.
When a pivot is copied in another place,
the place of pivot in the array is allowed to be overwritten by less element
that is searched forward from the first element.





The following is a pseudo-code instead of wikipedia.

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