(* ============================================================================
 IPC ** + + **
   ----------------------------------------------------------------------------
 `int c` `c`
 `int n` `array_v (int?, l, n)` ** n**
 `msgst 0 1 2`dataview

 note/note `int c` ****
 "" restore/takeout
 ATS array_ptr_takeout +
   ============================================================================ *)

dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

(* msgst 0 v 0 (, ) *)
fun ipc_send
  {n: int | n >= 1} {c: int} {l: addr}
  ( pf: array_v (int?, l, n)
  , st: msgst 0
  | p: ptr l
  , len: int n
  , v: int c
  ) : (array_v (int?, l, n), msgst 1 | int n, int c)

(* msgst 1 0 (, ) *)
fun ipc_recv
  {n: int | n >= 1} {c: int} {l: addr}
  ( pf: array_v (int?, l, n)
  , st: msgst 1
  | p: ptr l
  , wl: int n
  , wv: int c
  ) : (array_v (int?, l, n), msgst 2 | int n, int c)
