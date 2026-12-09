#include "share/atspre_staload.hats"
(* notenote** count **`count < n` / `count > 0`
 = push/pop count count head/tail
 `neg_queue_push_full` push `neg_queue_pop_empty` pop **rc=0** *)
staload "./queue.sats"

implement array_tabulate$fopr<int> (i: size_t): int = 0

implement next_idx {n}{i} (i, nsz) =
  if (i + g1i2u (1) < nsz) then (i + g1i2u (1)) else g1i2u (0)

(* count count *)
fun push_nocnt {n:int | n >= 1} {tail:nat | tail < n} {l:addr}
  (pf: array_v (int, l, n) | p: ptr l, tail: size_t tail, nsz: size_t n, v: int)
  : (array_v (int, l, n) | [k:nat | k < n] size_t k) = let
  val (e, r | q) = array_ptr_takeout (pf | p, tail)
  val () = !q := v
  prval pf1 = r (e)
  val nt = next_idx (tail, nsz)
in (pf1 | nt) end

fun pop_nocnt {n:int | n >= 1} {head:nat | head < n} {l:addr}
  (pf: array_v (int, l, n) | p: ptr l, head: size_t head, nsz: size_t n)
  : (array_v (int, l, n) | [k:nat | k < n] size_t k, int) = let
  val (e, r | q) = array_ptr_takeout (pf | p, head)
  val v = !q
  prval pf1 = r (e)
  val nh = next_idx (head, nsz)
in (pf1 | nh, v) end

implement main0 () = let
  val nsz = g1i2u (3)
  val (pf0, pfgc | p) = array_ptr_tabulate<int> (nsz)
  val (pf1 | t1) = push_nocnt (pf0 | p, g1i2u (0), nsz, 42)
  val (pf2 | t2) = push_nocnt (pf1 | p, t1, nsz, 43)
 val (pf3 | t3) = push_nocnt (pf2 | p, t2, nsz, 44) (* 3 *)
 val (pf4 | t4) = push_nocnt (pf3 | p, t3, nsz, 45) (* pushrc=0 *)
 (* poprc=0 pop pop *)
  val (pf5 | h1, v0) = pop_nocnt (pf4 | p, g1i2u (0), nsz)
  val (pf6 | h2, v1) = pop_nocnt (pf5 | p, h1, nsz)
  val (pf7 | h3, v2) = pop_nocnt (pf6 | p, h2, nsz)
  val (pf8 | h4, v3) = pop_nocnt (pf7 | p, h3, nsz)
 val (pf9 | h5, v4) = pop_nocnt (pf8 | p, h4, nsz) (* pop *)
  val () = println! ("ABL-OK v=", v0, ",", v1, ",", v2, ",", v3, ",", v4)
  val ((*freed*)) = array_ptr_free (pf9, pfgc | p)
  val _ = (t4, h5)
in () end
