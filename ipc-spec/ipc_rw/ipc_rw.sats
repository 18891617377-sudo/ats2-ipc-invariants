(* ============================================================================
 IPC A int
   ----------------------------------------------------------------------------
 bytebyte ****`int2byte0`prelude/SATS/char.sats:546
 byte `byte_t0ype`****" = "****
 int `int 42`"" measured-2026-11-12-ipc-rw.md

 note** takeout **
 `restore`+`takeout` `int`**""**
 ""`int c`
   ============================================================================ *)

viewtypedef ibuf (n: int) = @[int][n]

dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

(* v **** 0 "" int c *)
fun ipc_send
  {n: int | n >= 1} {c: int} {l: addr}
  ( pf: ibuf n @ l
  | p: ptr l
  , len: int n
  , v: int c
  ) : (ibuf n @ l, msgst 1 | int c)

(* **** 0 int c *)
fun ipc_recv
  {n: int | n >= 1} {c: int} {l: addr}
  ( pf: ibuf n @ l
  , st: msgst 1
  | p: ptr l
  , len: int n
  , w: int c
  ) : (ibuf n @ l, msgst 2 | int c)
