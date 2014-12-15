[Writing now...]  

The conventional swap needs three copies to exchange two elements.
The operation is  t <-- a, a <-- b, b <-- t.
I think this is a waste of time and space.
So I suggest **hole** method instead of swapping method.
This name is liken to the "Positive hole" in the electric current.  

1. Choose a last element as a pivot.  
2. Copy a pivot to a temporary area. Then a hole is dug.  
3. Copy a last element to a hole. Then the last position is a new hole.  
4. Search forward an element greater than or equal to a pivot until a hole.  
5. Copy the element to the hole. Then the found position is a new hole.  
6. Search backward an element greater than a pivot until a hole.  
7. Copy the element to the hole. Then the found position is a new hole.  
8. Exit loop when there is no element to search  

The following code is written in C.  

    char *hole = last;  // Select a last element as a pivot.    
    copy(pivot, hole);  // Copy the last element to a temporary area to dig a hole    
    char *lo = first, *hi = hole - length;    
    for (; lo < hole; lo += length) {    
    if (comp(lo, pivot) >= 0) {    
        copy(hole, lo);  // bury the hole  
        hole = lo;       // new hole  
        for (; hi > hole; hi -= length) {    
            if (comp(hi, pivot) < 0) {	// asymmetric comparison    
                copy(hole, hi);    
                hole = hi;    
            }    
        }    
    }    
