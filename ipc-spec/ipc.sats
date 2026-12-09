(* ============================================================================
 IPC v2
   ----------------------------------------------------------------------------
 note B = IPC
 **GMP ** patsopt -tcnote/note GMP
 ""

 ipc-invariants.md note
 I1 / I3 / I4
 I2 **** I1/I3
 I1/I3 ""I4 dataview
   ============================================================================ *)

(* ---- dataview ****
 0 = / 1 = / 2 =
 knowledge/official/intproginats-viewtype.md#dv-decl
 option_v (v:view+, bool) "dataview "---- *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

(* ----
 knowledge/official/intproginats-viewtype.md#arr-builtin ---- *)
viewtypedef buf (n: int) = @[byte][n]

(* ---- I1 buf /
 ---- *)
fun ipc_send
  {n: int | n >= 1} {l: addr}
  ( pf: buf n @ l
  | p: ptr l
  , len: int n
  ) : (buf n @ l | msgst 1)

(* ---- I4 **** msgst 0
 msgst 1---- *)
fun ipc_send_once
  {n: int | n >= 1} {l: addr}
  ( pf: buf n @ l
  , st: msgst 0
  | p: ptr l
  , len: int n
  ) : (buf n @ l | msgst 1)

(* ---- """"---- *)
fun ipc_recv
  {n: int | n >= 1} {l: addr}
  ( pf: buf n @ l
  , st: msgst 1
  | p: ptr l
  , len: int n
  ) : (buf n @ l | msgst 2)
