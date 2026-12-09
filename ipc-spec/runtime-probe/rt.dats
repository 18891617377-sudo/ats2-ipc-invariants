#include "share/atspre_staload.hats"
(* note 42 restore *)
implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := 42
  val x = !q
  val () = if x = 42 then println! ("RUNTIME-OK x=42") else println! ("RUNTIME-FAIL")
  prval pf1 = r (e)
  val () = array_ptr_free (pf1, pfgc | p)
in () end
