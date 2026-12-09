#include "share/atspre_staload.hats"
(* 7""array_v (int, l, n) *)
implement array_tabulate$fopr<int> (i: size_t): int = 0

fun poke {n:int|n>0}{l:addr} (pf: array_v (int, l, n) | p: ptr l, v: int): (array_v (int, l, n) | int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  val x = !q
  prval pf1 = r (e)
in (pf1 | x) end

fun peek {n:int|n>0}{l:addr} (pf: array_v (int, l, n) | p: ptr l): (array_v (int, l, n) | int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
in (pf1 | x) end

implement main0 () = let
  val (pf, pfgc | p) = array_ptr_tabulate<int> (g1i2u (3))
  val (pf1 | x1) = poke (pf | p, 42)
  val (pf2 | x2) = peek (pf1 | p)
  val () = println! ("poke=", x1, " peek=", x2)
  val () = array_ptr_free (pf2, pfgc | p)
in () end
