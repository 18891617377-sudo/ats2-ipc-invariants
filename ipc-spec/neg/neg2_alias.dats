#include "share/atspre_staload.hats"
 **I2** I2 I1/I3 note
 "" *)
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
fun dup {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l, buf n @ l) =
  (pf, pf)
