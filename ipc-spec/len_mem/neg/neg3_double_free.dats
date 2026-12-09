#include "share/atspre_staload.hats"
(* / *)
staload "./../len_mem.sats"

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
  val ((*freed1*)) = array_ptr_free (pf, pfgc | p)
 val ((*freed2*)) = array_ptr_free (pf, pfgc | p) (* *)
in () end
