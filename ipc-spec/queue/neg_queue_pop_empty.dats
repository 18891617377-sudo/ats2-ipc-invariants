#include "share/atspre_staload.hats"
(* note** pop** n=3count=0pop `count > 0`
 -tc rc=1 `0 > 0`AP-3 *)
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
 (* pushcount = 0 *)
 val (pf1 | h1, c1, v0) = queue_pop (pf0 | p, g1i2u (0), g1i2u (0), nsz) (* pop *)
  val ((*f*)) = array_ptr_free (pf1, pfgc | p)
  val _ = (h1, c1, v0)
in () end
