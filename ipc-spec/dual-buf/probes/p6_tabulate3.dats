#include "share/atspre_staload.hats"
(* 6array_ptr_tabulate array_v (int, l, n) *)
implement array_tabulate$fopr<int> (i: size_t): int = g0u2i (i) + 42

fun peek {n:int}{l:addr} (pf: array_v (int, l, n) | p: ptr l): (array_v (int, l, n) | int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (1))
  val x = !q
  prval pf1 = r (e)
in (pf1 | x) end

implement main0 () = let
  val (pf, pfgc | p) = array_ptr_tabulate<int> (g1i2u (3))
  val (pf1 | x) = peek (pf | p)
  val () = println! ("x=", x)
  val () = array_ptr_free (pf1, pfgc | p)
in () end
