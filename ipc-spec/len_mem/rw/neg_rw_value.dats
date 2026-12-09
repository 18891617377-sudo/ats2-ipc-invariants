#include "share/atspre_staload.hats"
(* 42** 43** int 42 *)
(* note/note** takeout ** restore/takeout int
 ******** *)
staload "./rw_common.sats"

implement expect43 (x) = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (elem_pf, restore | p_at) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !p_at := 42
  val x = !p_at
 val () = expect43 (x) (* x : int 42 43 *)
  prval pf_arr = restore (elem_pf)
  val ((*freed*)) = array_ptr_free (pf_arr, pfgc | p)
in () end
