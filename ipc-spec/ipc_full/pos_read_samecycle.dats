#include "share/atspre_staload.hats"
(* ** takeout ** 42 42 rc=0
 send/recv *)

fun expect42 (x: int 42): void = ()
fun expect43 (x: int 43): void = ()
fun ignore {k:int} (x: int k): void = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (2))
  val () = !q := 42
  val x = !q
  val () = expect42 (x)
  prval pf1 = r (e)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
in () end
