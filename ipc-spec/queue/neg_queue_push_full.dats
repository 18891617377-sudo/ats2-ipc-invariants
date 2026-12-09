#include "share/atspre_staload.hats"
(* note** push** n=3count 3push `count < n`
 -tc rc=1 `3 < 3`AP-3 *)
staload "./queue.sats"

implement array_tabulate$fopr<int> (i: size_t): int = 0

implement next_idx {n}{i} (i, nsz) =
  if (i + g1i2u (1) < nsz) then (i + g1i2u (1)) else g1i2u (0)

implement queue_push (pf | p, cnt, tail, nsz, v) = let
  val (e, r | q) = array_ptr_takeout (pf | p, tail)
  val () = !q := v
  prval pf1 = r (e)
  val nt = next_idx (tail, nsz)
  val nc = cnt + g1i2u (1)
in (pf1 | nt, nc) end

implement queue_pop (pf | p, cnt, head, nsz) = let
  val (e, r | q) = array_ptr_takeout (pf | p, head)
  val v = !q
  prval pf1 = r (e)
  val nh = next_idx (head, nsz)
  val nc = cnt - g1i2u (1)
in (pf1 | nh, nc, v) end

implement main0 () = let
  val nsz = g1i2u (3)
  val (pf0, pfgc | p) = array_ptr_tabulate<int> (nsz)
  val (pf1 | t1, c1) = queue_push (pf0 | p, g1i2u (0), g1i2u (0), nsz, 42)
  val (pf2 | t2, c2) = queue_push (pf1 | p, c1, t1, nsz, 43)
 val (pf3 | t3, c3) = queue_push (pf2 | p, c2, t2, nsz, 44) (* count = 3 = n *)
 val (pf4 | t4, c4) = queue_push (pf3 | p, c3, t3, nsz, 45) (* push *)
  val ((*f*)) = array_ptr_free (pf4, pfgc | p)
  val _ = (t4, c4)
in () end
