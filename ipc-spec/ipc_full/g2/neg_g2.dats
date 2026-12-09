#include "share/atspre_staload.hats"
staload "./g2.sats"
implement ipc_send_at_g2 {n}{i}{l} (pf, st | p, len, idx, v) = let
  prval MSGunsent () = st
  prval @(pfLH, pfT) = array_v_split_at (pf | (idx + g1i2u (1)))
  prval @(pfL, pfM) = array_v_split_at (pfLH | idx)
  val pi = ptr_add<int> (p, idx)
  val (e, r | q) = array_ptr_takeout (pfM | pi, g1i2u (0))
  val () = !q := v
  prval pfM1 = r (e)
  prval pfLH1 = array_v_unsplit (pfL, pfM1)
  prval pf1 = array_v_unsplit (pfLH1, pfT)
in (pf1, SLOT (), MSGsent () | len) end

prfun need_slot3 .<>. (sl: slot 3):<prf> void = let prval SLOT () = sl in () end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (pf1, sl, st1 | n1) = ipc_send_at_g2 (pf, MSGunsent () | p, 5, g1i2u (2), 42)
 prval () = need_slot3 (sl) (* slot 2 slot 3 3 == 2 *)
  prval MSGsent () = st1
  val () = array_ptr_free (pf1, pfgc | p)
  val _ = n1
in () end
