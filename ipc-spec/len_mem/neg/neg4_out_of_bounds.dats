#include "share/atspre_staload.hats"
(* n=5 i=5 i < n *)
staload "./../len_mem.sats"

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
 val (elem_pf, restore | p_at) = array_ptr_takeout (pf | p, g1i2u (5)) (* 5 < 5 *)
  prval pf_arr = restore (elem_pf)
  val ((*freed*)) = array_ptr_free (pf_arr, pfgc | p)
in () end
