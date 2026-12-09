#include "share/atspre_staload.hats"
(* ""**** unsent -> send_once -> recv
 note""
 msgst 2 *)
staload "./../ipc.sats"

implement
ipc_send {n} {l} (pf | p, len) = (pf | MSGsent ())

implement
ipc_send_once {n} {l} (pf, st | p, len) =
  (let prval MSGunsent () = st in (pf | MSGsent ()) end)

implement
ipc_recv {n} {l} (pf, st | p, len) =
  (let prval MSGsent () = st in (pf | MSGrecv ()) end)

(* send_once + recv *)
fun lifecycle {n:int|n>=1}{l:addr}
  ( pf: buf n @ l, st: msgst 0 | p: ptr l, len: int n )
  : (buf n @ l | msgst 2) =
  let
    val (pf1 | st1) = ipc_send_once (pf, st | p, len)
    val (pf2 | st2) = ipc_recv (pf1, st1 | p, len)
  in
    (pf2 | st2)
  end
