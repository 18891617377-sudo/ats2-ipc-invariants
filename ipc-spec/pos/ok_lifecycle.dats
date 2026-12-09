#include "share/atspre_staload.hats"
(* unsent --send_once--> sent --recv--> recv *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()
viewtypedef buf (n: int) = @[byte][n]
fun ipc_send {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l | msgst 1) = (pf | MSGsent ())
fun ipc_send_once {n:int|n>=1}{l:addr} (pf: buf n @ l, st: msgst 0 | p: ptr l, len: int n): (buf n @ l | msgst 1) =
  let prval MSGunsent () = st in (pf | MSGsent ()) end
fun ipc_recv {n:int|n>=1}{l:addr} (pf: buf n @ l, st: msgst 1 | p: ptr l, len: int n): (buf n @ l | msgst 2) =
  let prval MSGsent () = st in (pf | MSGrecv ()) end
fun lifecycle {n:int|n>=1}{l:addr} (pf: buf n @ l, st: msgst 0 | p: ptr l, len: int n): (buf n @ l | msgst 2) =
  let
    val (pf1 | st1) = ipc_send_once (pf, st | p, len)
    val (pf2 | st2) = ipc_recv (pf1, st1 | p, len)
  in
    (pf2 | st2)
  end
