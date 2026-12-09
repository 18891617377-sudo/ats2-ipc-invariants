#include "share/atspre_staload.hats"
(* 2 slot 2 idx=3 / slot 3 rc=1 2 == 3 *)
staload "./ipc_at.sats"

implement ipc_send_at {n}{i}{l} (pf, st | p, len, idx, v) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val () = !q := v
  prval pf1 = r (e)
in (pf1, SLOT (), MSGsent () | len) end

implement ipc_recv_at {n}{i}{l} (pf, sl, st | p, len, idx) = let
  prval MSGsent () = st
  prval SLOT () = sl
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, SLOT (), MSGrecv () | len) end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (pf1, sl1, st1 | n1) = ipc_send_at (pf, MSGunsent () | p, 5, g1i2u (2), 42)
  val (pf2, sl2, st2 | n2) = ipc_recv_at (pf1, sl1, st1 | p, n1, g1i2u (3))
  val () = (let prval SLOT () = sl2 in () end)
  val () = (let prval MSGrecv () = st2 in () end)
  val _ = n2
  val ((*freed*)) = array_ptr_free (pf2, pfgc | p)
in () end
