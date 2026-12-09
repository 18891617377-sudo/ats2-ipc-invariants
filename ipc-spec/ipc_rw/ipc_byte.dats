#include "share/atspre_staload.hats"

(* note/note** takeout ** restore/takeout int
 ******** *)
(* B byte **** int2byte0 / i2byteprelude/SATS/char.sats:546,555
 "byte "rc=0**** *)
implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
 val () = !q := int2byte0 (42) (* byte *)
 val v = !q (* byte *)
  prval pf1 = r (e)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
  val _ = v
in () end
