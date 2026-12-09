#include "share/atspre_staload.hats"

(* note/note** takeout ** restore/takeout int
 ******** *)
staload "./ipc_rw.sats"

implement ipc_send {n}{c}{l} (pf | p, len, v) = let
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
 val () = !q := v (* *)
  prval pf1 = r (e)
in
  (pf1, MSGsent () | v)
end

implement ipc_recv {n}{c}{l} (pf, st | p, len, w) = let
  prval MSGsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
 val x = !q (* *)
  prval pf1 = r (e)
 val _ = x (* note *)
in
  (pf1, MSGrecv () | w)
end
