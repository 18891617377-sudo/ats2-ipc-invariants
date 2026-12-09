#include "share/atspre_staload.hats"

(* note/note** takeout ** restore/takeout int
 ******** *)
(* "" takeout
 **** *)
staload "./rw_common.sats"

implement expect42 (x) = ()
implement expect43 (x) = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (elem_pf,  restore  | p_at)  = array_ptr_takeout (pf | p, g1i2u (0))
 val (elem_pf2, restore2 | p_at2) = array_ptr_takeout (pf | p, g1i2u (0)) (* *)
  val () = !p_at  := 42
 val () = !p_at2 := 43 (* *)
  val x = !p_at
  val () = expect42 (x)
  prval pf_arr  = restore  (elem_pf)
  prval pf_arr2 = restore2 (elem_pf2)
  val ((*freed*)) = array_ptr_free (pf_arr, pfgc | p)
in () end
