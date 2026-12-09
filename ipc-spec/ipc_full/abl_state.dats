#include "share/atspre_staload.hats"
(* ipc_recv msgst 1 msgst 0 ipc_recv_abl
 **** 9
 msgst 0 recv rc=0"" *)
staload "./ipc_full.sats"

implement ipc_send {n}{c}{l} (pf, st | p, len, v) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, MSGsent () | len, v) end

(* msgst 1 msgst 0 .dats *)
fun ipc_recv_abl {n:int|n>=1}{c:int}{l:addr}
  ( pf: array_v (int?, l, n), st: msgst 0 | p: ptr l, wl: int n, wv: int c )
  : (array_v (int?, l, n), msgst 2 | int n, int c) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, MSGrecv () | wl, wv) end

fun bad {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
 val (pf1, st1 | n1, v1) = ipc_recv_abl (pf, st | p, 5, 42) (* 0 *)
    val () = (let prval MSGrecv () = st1 in () end)
    val _ = n1
    val _ = v1
  in (pf1 | ()) end
