#include "share/atspre_staload.hats"
(* notenote****" "
 note/note n=3 + + *)
fun expect42 (x: int 42): void = ()
fun expect43 (x: int 43): void = ()
fun expect44 (x: int 44): void = ()

implement main0 () = let
  val asz = g1i2u (3)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
 (* 0 *)
  val (e0, r0 | q0) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q0 := 42
  val x0 = !q0
  val () = expect42 (x0)
  prval pf1 = r0 (e0)
 (* 1 *)
  val (e1, r1 | q1) = array_ptr_takeout (pf1 | p, g1i2u (1))
  val () = !q1 := 43
  val x1 = !q1
  val () = expect43 (x1)
  prval pf2 = r1 (e1)
 (* 2 *)
  val (e2, r2 | q2) = array_ptr_takeout (pf2 | p, g1i2u (2))
  val () = !q2 := 44
  val x2 = !q2
  val () = expect44 (x2)
  prval pf3 = r2 (e2)
  val () = println! ("MULTI-OK x0=42 x1=43 x2=44")
  val () = array_ptr_free (pf3, pfgc | p)
in () end
