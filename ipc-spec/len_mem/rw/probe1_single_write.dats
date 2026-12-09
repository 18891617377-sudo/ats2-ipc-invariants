#include "share/atspre_staload.hats"
(* 1 43 takeout int 43 *)
(* note/note** takeout ** restore/takeout int
 ******** *)
staload "./rw_common.sats"
implement expect42 (x) = ()
implement expect43 (x) = ()
implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (e1, r1 | q1) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q1 := 43
  val x = !q1
  val () = expect43 (x)
  prval pf1 = r1 (e1)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
in () end
