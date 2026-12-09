#include "share/atspre_staload.hats"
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
