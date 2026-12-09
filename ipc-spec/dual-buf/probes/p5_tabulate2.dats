#include "share/atspre_staload.hats"
(* 5note notearray_ptr_tabulate **** array_v (int, l, n)
 takeout/restore int top(int)
 note bug {n>1}
 p6_tabulate3.dats " {n>1} rc=1" *)
implement array_tabulate$fopr<int> (i: size_t): int = g0u2i (i) + 42

fun peekat {n:int | n > 1} {l:addr}
  (pf: array_v (int, l, n) | p: ptr l): (array_v (int, l, n) | int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (1))
  val x = !q
  prval pf1 = r (e)
in (pf1 | x) end

implement main0 () = let
  val (pf, pfgc | p) = array_ptr_tabulate<int> (g1i2u (3))
  val (pf1 | x) = peekat (pf | p)
  val () = println! ("P5-OK x=", x)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
in () end
