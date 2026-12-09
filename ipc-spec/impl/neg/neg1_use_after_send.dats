#include "share/atspre_staload.hats"
(* ipc_send pf I1 *)
staload "./../../ipc.sats"

implement ipc_send {n} {l} (pf | p, len) = (pf | MSGsent ())
implement ipc_send_once {n} {l} (pf, st | p, len) = (let prval MSGunsent () = st in (pf | MSGsent ()) end)
implement ipc_recv {n} {l} (pf, st | p, len) = (let prval MSGsent () = st in (pf | MSGrecv ()) end)

fun misuse {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l | msgst 1) =
  let
    val (pf2 | st) = ipc_send (pf | p, len)
  in
    (pf | st)
  end
