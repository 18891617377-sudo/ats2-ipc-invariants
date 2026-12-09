#include "share/atspre_staload.hats"
staload "./ipc_intw.sats"

primplmnt payload_make {c}{n} (v, len) = PAYLOAD ()

implement ipc_send_intw {n}{c}{l} (pf, pl, st | p, len, v) = let
  prval MSGunsent () = st
  prval PAYLOAD () = pl
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, PAYLOAD (), MSGsent () | len, v) end
