#include "share/atspre_staload.hats"
(* H indexed size_t count note count+1 / count-1 *)
fun next_idx {n:int | n >= 1} {i:nat | i < n}
  (i: size_t i, nsz: size_t n) : [k:nat | k < n] size_t k =
  if (i + g1i2u (1) < nsz) then (i + g1i2u (1)) else g1i2u (0)

fun push {n:int | n >= 1} {count:nat | count < n} {tail:nat | tail < n} {l:addr}
  (pf: array_v (int, l, n) | p: ptr l, cnt: size_t count, tail: size_t tail, nsz: size_t n, v: int)
  : (array_v (int, l, n) | [k:nat | k < n] size_t k, size_t (count + 1)) = let
  val (e, r | q) = array_ptr_takeout (pf | p, tail)
  val () = !q := v
  prval pf1 = r (e)
  val nt = next_idx (tail, nsz)
  val nc = cnt + g1i2u (1)
in (pf1 | nt, nc) end

fun pop {n:int | n >= 1} {count:nat | count > 0} {head:nat | head < n} {l:addr}
  (pf: array_v (int, l, n) | p: ptr l, cnt: size_t count, head: size_t head, nsz: size_t n)
  : (array_v (int, l, n) | [k:nat | k < n] size_t k, size_t (count - 1), int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, head)
  val v = !q
  prval pf1 = r (e)
  val nh = next_idx (head, nsz)
  val nc = cnt - g1i2u (1)
in (pf1 | nh, nc, v) end

implement array_tabulate$fopr<int> (i: size_t): int = 0

implement main0 () = let
  val nsz = g1i2u (3)
  val (pf0, pfgc | p) = array_ptr_tabulate<int> (nsz)
  val (pf1 | t1, c1) = push (pf0 | p, g1i2u (0), g1i2u (0), nsz, 42)
  val (pf2 | t2, c2) = push (pf1 | p, c1, t1, nsz, 43)
  val (pf3 | t3, c3) = push (pf2 | p, c2, t2, nsz, 44)
  val (pf4 | h1, c4, v0) = pop (pf3 | p, c3, g1i2u (0), nsz)
  val (pf5 | t4, c5) = push (pf4 | p, c4, t3, nsz, 45)
  val (pf6 | h2, c6, v1) = pop (pf5 | p, c5, h1, nsz)
  val (pf7 | h3, c7, v2) = pop (pf6 | p, c6, h2, nsz)
  val (pf8 | h4, c8, v3) = pop (pf7 | p, c7, h3, nsz)
  val () = println! ("v=", v0, ",", v1, ",", v2, ",", v3, " c=", c8)
  val ((*f*)) = array_ptr_free (pf8, pfgc | p)
  val _ = (h4, t4)
in () end
