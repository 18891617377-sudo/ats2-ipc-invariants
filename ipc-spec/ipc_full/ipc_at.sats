(* IPC ****note
 //int c / int n / msgst 012 ipc_full
 ****size_t i + {i:nat | i < n}
 ****slot i " i "
 `if idx < nsz`**** note *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

dataview slot (i: int) = SLOT (i) of ()

fun ipc_send_at
  {n: int | n >= 1} {i: nat | i < n} {l: addr}
  ( pf: array_v (int?, l, n)
  , st: msgst 0
  | p: ptr l
  , len: int n
  , idx: size_t i
  , v: int
  ) : (array_v (int?, l, n), slot i, msgst 1 | int n)

fun ipc_recv_at
  {n: int | n >= 1} {i: nat | i < n} {l: addr}
  ( pf: array_v (int?, l, n)
  , sl: slot i
  , st: msgst 1
  | p: ptr l
  , len: int n
  , idx: size_t i
  ) : (array_v (int?, l, n), slot i, msgst 2 | int n)
