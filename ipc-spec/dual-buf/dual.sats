(* dual.sats -notenote
 A = array_v (int, l1, 3)
 B = array_v (int, l2, 3) note
 3+ 012 +
 A = B note
 n=3 n + note
 B array_v (int?, l2, 3) `int?` restore/takeout top(int)
 int note B "" *)

dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

fun ipc_send_dual
  {l1, l2: addr}
 ( pf_s: array_v (int, l1, 3) (* *)
 , pf_r: array_v (int, l2, 3) (* *)
  , st: msgst 0
  | p_s: ptr l1, p_r: ptr l2, len: int 3
  ) : ( array_v (int, l1, 3)
      , array_v (int, l2, 3)
      , msgst 1 | int 3 )

fun ipc_recv_dual
  {l2: addr}
  ( pf_r: array_v (int, l2, 3)
  , st: msgst 1
  | p_r: ptr l2, len: int 3
  ) : ( array_v (int, l2, 3), msgst 2 | int 3, int, int, int )
