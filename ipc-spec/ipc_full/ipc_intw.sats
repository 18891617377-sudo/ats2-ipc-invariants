(* ============================================================================
 intertwined""""****
   ----------------------------------------------------------------------------
 payload (c; n) payload_make {c}{n} (v: int c, len: int n)
 " c"" n"
 c n n c

 note "****"
 "c n" c ""
 "**pairing**""****"
   ============================================================================ *)

dataview payload (c: int, n: int) = PAYLOAD (c, n) of ()

dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

(* payload c n *)
prfun payload_make {c: int} {n: int} (v: int c, len: int n): payload (c, n)

(* c npayload(c,n) 0 *)
fun ipc_send_intw
  {n: int | n >= 1} {c: int} {l: addr}
  ( pf: array_v (int?, l, n)
  , pl: payload (c, n)
  , st: msgst 0
  | p: ptr l
  , len: int n
  , v: int c
  ) : (array_v (int?, l, n), payload (c, n), msgst 1 | int n, int c)

(* *)
fun ipc_recv_intw
  {n: int | n >= 1} {c: int} {l: addr}
  ( pf: array_v (int?, l, n)
  , pl: payload (c, n)
  , st: msgst 1
  | p: ptr l
  , wl: int n
  , wv: int c
  ) : (array_v (int?, l, n), payload (c, n), msgst 2 | int n, int c)
