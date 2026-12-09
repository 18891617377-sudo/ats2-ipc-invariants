#include "share/atspre_staload.hats"
(* 1array_v (int?, l, n) *)
implement main0 () = let
  val asz = g1i2u (3)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
  val () = array_ptr_free (pf1, pfgc | p)
  val _ = x
in () end
