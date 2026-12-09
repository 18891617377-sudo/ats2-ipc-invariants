#include "share/atspre_staload.hats"
(* ipc_recv msgst 2 I3 *)
staload "./../../ipc.sats"

implement ipc_send {n} {l} (pf | p, len) = (pf | MSGsent ())
implement ipc_send_once {n} {l} (pf, st | p, len) = (let prval MSGunsent () = st in (pf | MSGsent ()) end)
implement ipc_recv {n} {l} (pf, st | p, len) = (let prval MSGsent () = st in (pf | MSGrecv ()) end)

fun misuse2 {n:int|n>=1}{l:addr} (pf: buf n @ l, st: msgst 0 | p: ptr l, len: int n): (buf n @ l) =
  let
    val (pf1 | st1) = ipc_send_once (pf, st | p, len)
    val (pf2 | st2) = ipc_recv (pf1, st1 | p, len)
  in
 pf2 (* st2 *)
  end
