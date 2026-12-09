#include "share/atspre_staload.hats"
(* notenote IPCn=3
 push 42/43/44tail 012count=3 pop 42 push 45 0 tail 2**0 **
 pop 43/44/45head 120 FIFO + QUEUE-OK *)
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
 val (pf0, pfgc | p) = array_ptr_tabulate<int> (nsz) (* 0/0/0 *)
 (* pushtail 012count 03 *)
  val (pf1 | t1, c1) = queue_push (pf0 | p, g1i2u (0), g1i2u (0), nsz, 42)
  val (pf2 | t2, c2) = queue_push (pf1 | p, c1, t1, nsz, 43)
  val (pf3 | t3, c3) = queue_push (pf2 | p, c2, t2, nsz, 44)
 (* pop 42head 01count 32 *)
  val (pf4 | h1, c4, v0) = queue_pop (pf3 | p, c3, g1i2u (0), nsz)
 (* push 45 2 = 0 ****count 23 *)
  val (pf5 | t4, c5) = queue_push (pf4 | p, c4, t3, nsz, 45)
 (* pop 43 / 44 / 45head 120 *)
  val (pf6 | h2, c6, v1) = queue_pop (pf5 | p, c5, h1, nsz)
  val (pf7 | h3, c7, v2) = queue_pop (pf6 | p, c6, h2, nsz)
  val (pf8 | h4, c8, v3) = queue_pop (pf7 | p, c7, h3, nsz)
  val () = (if (v0 = 42) && (v1 = 43) && (v2 = 44) && (v3 = 45)
            then println! ("QUEUE-OK p0=", v0, " p1=", v1, " p2=", v2, " p3=", v3)
            else println! ("QUEUE-FAIL p0=", v0, " p1=", v1, " p2=", v2, " p3=", v3))
  val ((*freed*)) = array_ptr_free (pf8, pfgc | p)
  val _ = (h4, t4, c8)
in () end
