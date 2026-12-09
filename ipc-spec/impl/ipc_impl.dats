#include "share/atspre_staload.hats"
(* ============================================================================
 IPC ****
   ----------------------------------------------------------------------------
 ../ipc.sats/
 /
 **** "" **** ""
   ============================================================================ *)
staload "./../ipc.sats"

(* I1"" *)
implement ipc_send {n} {l} (pf | p, len) = (pf | MSGsent ())

(* I4 msgst 0 *)
implement ipc_send_once {n} {l} (pf, st | p, len) =
  (let prval MSGunsent () = st in (pf | MSGsent ()) end)

(* msgst 1 msgst 2 *)
implement ipc_recv {n} {l} (pf, st | p, len) =
  (let prval MSGsent () = st in (pf | MSGrecv ()) end)
