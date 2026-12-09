#include "share/atspre_staload.hats"
(* 42 42 int c rc=0 *)
(* note/note** takeout ** restore/takeout int
 ******** *)
staload "./ipc_rw.sats"

implement ipc_send {n}{c}{l} (pf | p, len, v) = let
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, MSGsent () | v) end

implement ipc_recv {n}{c}{l} (pf, st | p, len, w) = let
  prval MSGsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, MSGrecv () | w) end

fun expect42 (x: int 42): void = ()
fun expect43 (x: int 43): void = ()

fun chain {l:addr} (pf: ibuf 5 @ l | p: ptr l, len: int 5): (ibuf 5 @ l, msgst 2 | void) =
  let
    val (pf1, st1 | w1) = ipc_send (pf | p, len, 42)
    val (pf2, st2 | w2) = ipc_recv (pf1, st1 | p, len, w1)
    val () = expect42 (w2)
  in (pf2, st2 | ()) end
