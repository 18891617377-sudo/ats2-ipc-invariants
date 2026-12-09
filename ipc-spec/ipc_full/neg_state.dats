#include "share/atspre_staload.hats"
(* 3 msgst 0 ipc_recv msgst 1 rc=1 *)
staload "./ipc_full.sats"
implement ipc_send {n}{c}{l} (pf, st | p, len, v) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, MSGsent () | len, v) end
implement ipc_recv {n}{c}{l} (pf, st | p, wl, wv) = let
  prval MSGsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, MSGrecv () | wl, wv) end

fun bad {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
 val (pf1, st1 | n1, v1) = ipc_recv (pf, st | p, 5, 42) (* 0 1 *)
 val () = (let prval MSGrecv () = st1 in () end) (* st1"" *)
    val _ = n1
    val _ = v1
  in (pf1 | ()) end
