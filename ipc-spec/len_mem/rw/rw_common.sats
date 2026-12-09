(* array_v (int?, l, n) ****
 array_ptr_takeout a? @ (l+i*sizeof(a)) at-view
 + `!p_at := v` a? a
 + restore array_v (a, l, n)
 prelude/SATS/array.sats array_ptr_takeout {i:nat | i < n} *)
fun expect42 (x: int 42): void
fun expect43 (x: int 43): void
