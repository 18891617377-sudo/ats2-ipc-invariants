#include "share/atspre_staload.hats"
(* payload(42,5) + n=5 + v=42 + state 0 rc=0 *)
staload "./ipc_intw.sats"

primplmnt payload_make {c}{n} (v, len) = PAYLOAD ()

implement ipc_send_intw {n}{c}{l} (pf, pl, st | p, len, v) = let
  prval MSGunsent () = st
  prval PAYLOAD () = pl
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, PAYLOAD (), MSGsent () | len, v) end

implement ipc_recv_intw {n}{c}{l} (pf, pl, st | p, wl, wv) = let
  prval MSGsent () = st
  prval PAYLOAD () = pl
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, PAYLOAD (), MSGrecv () | wl, wv) end

fun chain {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
    prval pl = payload_make (42, 5)
    val (pf1, pl1, st1 | n1, v1) = ipc_send_intw (pf, pl, st | p, 5, 42)
    val (pf2, pl2, st2 | n2, v2) = ipc_recv_intw (pf1, pl1, st1 | p, n1, v1)
    val () = (let prval PAYLOAD () = pl2 in () end)
    val () = (let prval MSGrecv () = st2 in () end)
    val _ = n2
    val _ = v2
  in (pf2 | ()) end
