#include "share/atspre_staload.hats"
(* 4array_v (int?, l, n) array_v (int, l, n)INV *)
fun need_inited {n:int}{l:addr} (pf: array_v (int, l, n) | p: ptr l): void = ()
implement main0 () = let
  val (pf, pfgc | p) = array_ptr_alloc<int> (g1i2u (3))   (* array_v (int?, l, 3) *)
  val () = need_inited (pf | p)
  val () = array_ptr_free (pf, pfgc | p)
in () end
