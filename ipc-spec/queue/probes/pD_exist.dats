#include "share/atspre_staload.hats"
(* D [k:nat|k<n] {i:nat|i<n} *)
fun next_idx {n:int | n >= 1} {i:nat | i < n}
  (i: size_t i, nsz: size_t n) : [k:nat | k < n] size_t k =
  if (i + g1i2u (1) < nsz) then (i + g1i2u (1)) else g1i2u (0)

fun peek {n:int | n >= 1} {i:nat | i < n} {l:addr}
  (pf: array_v (int, l, n) | p: ptr l, i: size_t i) : (array_v (int, l, n) | int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, i)
  val v = !q
  prval pf1 = r (e)
in (pf1 | v) end

implement array_tabulate$fopr<int> (i: size_t): int = 0

implement main0 () = let
  val nsz = g1i2u (3)
  val (pf, pfgc | p) = array_ptr_tabulate<int> (nsz)
  val k = next_idx (g1i2u (2), nsz)
  val (pf1 | v) = peek (pf | p, k)
  val () = println! ("v=", v)
  val ((*f*)) = array_ptr_free (pf1, pfgc | p)
in () end
