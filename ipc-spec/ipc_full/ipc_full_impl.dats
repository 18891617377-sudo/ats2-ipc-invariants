#include "share/atspre_staload.hats"
staload "./ipc_full.sats"

implement ipc_send {n}{c}{l} (pf, st | p, len, v) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
 val () = !q := v (* *)
  prval pf1 = r (e)
in
  (pf1, MSGsent () | len, v)
end

implement ipc_recv {n}{c}{l} (pf, st | p, wl, wv) = let
  prval MSGsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
 val x = !q (* *)
  prval pf1 = r (e)
  val _ = x
in
  (pf1, MSGrecv () | wl, wv)
end
