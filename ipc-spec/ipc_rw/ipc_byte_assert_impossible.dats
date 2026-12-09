#include "share/atspre_staload.hats"

(* note/note** takeout ** restore/takeout int
 ******** *)
(* B ****byte `byte_t0ype`
 " byte 42"****
 rc=1"B " *)
fun expect42 (x: int 42): void = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := int2byte0 (42)
  val v = !q                          (* v : byte *)
 val () = expect42 (v) (* type errorbyte int 42 *)
  prval pf1 = r (e)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
in () end
