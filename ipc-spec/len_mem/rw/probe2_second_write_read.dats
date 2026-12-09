#include "share/atspre_staload.hats"
(* 2 42 43 **** int 43 int *)
(* note/note** takeout ** restore/takeout int
 ******** *)
staload "./rw_common.sats"
implement expect42 (x) = ()
implement expect43 (x) = ()
implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (e1, r1 | q1) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q1 := 42
  prval pf1 = r1 (e1)
  val (e2, r2 | q2) = array_ptr_takeout (pf1 | p, g1i2u (0))
  val () = !q2 := 43
  val x = !q2
  val () = expect43 (x)
  prval pf2 = r2 (e2)
  val ((*freed*)) = array_ptr_free (pf2, pfgc | p)
in () end
