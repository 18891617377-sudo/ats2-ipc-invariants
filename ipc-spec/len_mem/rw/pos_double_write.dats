#include "share/atspre_staload.hats"

(* note/note** takeout ** restore/takeout int
 ******** *)
(* **** 43
 n=5 takeout 0 42 restore takeout 0 43 restore takeout 0 43 *)
staload "./rw_common.sats"

implement expect42 (x) = ()
implement expect43 (x) = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)

 (* 42 *)
  val (e1, r1 | q1) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q1 := 42
  prval pf1 = r1 (e1)

 (* 43 *)
  val (e2, r2 | q2) = array_ptr_takeout (pf1 | p, g1i2u (0))
  val () = !q2 := 43
  prval pf2 = r2 (e2)

 (* *)
  val (e3, r3 | q3) = array_ptr_takeout (pf2 | p, g1i2u (0))
 val x = !q3 (* x : int 43 *)
 val () = expect43 (x) (* 43 *)
  prval pf3 = r3 (e3)

  val ((*freed*)) = array_ptr_free (pf3, pfgc | p)
in () end
