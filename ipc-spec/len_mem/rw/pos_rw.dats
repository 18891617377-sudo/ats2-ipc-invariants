#include "share/atspre_staload.hats"
(* n=5 0 ** 42** **** 42 *)
(* note/note** takeout ** restore/takeout int
 ******** *)
staload "./rw_common.sats"

implement expect42 (x) = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)          (* array_v (int?, l, 5) *)
  val (elem_pf, restore | p_at) = array_ptr_takeout (pf | p, g1i2u (0))
 val () = !p_at := 42 (* int? @ int 42 @ *)
 val x = !p_at (* x : int 42 *)
 val () = expect42 (x) (* 42 *)
  prval pf_arr = restore (elem_pf)
  val ((*freed*)) = array_ptr_free (pf_arr, pfgc | p)
in () end
