#include "share/atspre_staload.hats"
(* payload 43 v=42 rc=1
 "" 9/10 *)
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
    prval pl = payload_make (43, 5)
    val (pf1, pl1, st1 | n1, v1) = ipc_send_intw (pf, pl, st | p, 5, 42)
    val () = (let prval PAYLOAD () = pl1 in () end)
    val () = (let prval MSGsent () = st1 in () end)
    val _ = n1
    val _ = v1
  in (pf1 | ()) end
