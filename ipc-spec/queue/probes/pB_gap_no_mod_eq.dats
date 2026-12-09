#include "share/atspre_staload.hats"
(* B**/** count = (tail-head+n) mod n ****
 push 42 0 count=1tail=1
 ** head=2** pophead tail count 1
 **rc=0** 2 0 *)
(* notenote****
 "" head/count rc=0
 regress-ablation.sh **** -tc rc=0 + GAP-READ
 rc=1 "" *)
staload "../queue.sats"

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
 (* head 0 2 head<3 *)
  val (pf2 | h1, c2, v) = queue_pop (pf1 | p, c1, g1i2u (2), nsz)
 val () = println! ("GAP-READ v=", v, " ( 42)")
  val ((*freed*)) = array_ptr_free (pf2, pfgc | p)
  val _ = (h1, t1, c2)
in () end
