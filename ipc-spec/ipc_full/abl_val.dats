#include "share/atspre_staload.hats"
(* " = 43" ignore 5 rc=0 *)
(* note/note takeout *)
staload "./ipc_full.sats"
implement ipc_send {n}{c}{l} (pf, st | p, len, v) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, MSGsent () | len, v) end
implement ipc_recv {n}{c}{l} (pf, st | p, wl, wv) = let
  prval MSGsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, MSGrecv () | wl, wv) end
fun expect43 (x: int 43): void = ()
fun ignore {k:int} (x: int k): void = ()
fun expect5  (x: int 5): void  = ()

fun chain {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
    val (pf1, st1 | n1, v1) = ipc_send (pf, st | p, 5, 42)
    val (pf2, st2 | n2, v2) = ipc_recv (pf1, st1 | p, n1, v1)
    val () = expect5 (n2)
    val () = ignore (v2)
    val () = (let prval MSGrecv () = st2 in () end)
  in (pf2 | ()) end
