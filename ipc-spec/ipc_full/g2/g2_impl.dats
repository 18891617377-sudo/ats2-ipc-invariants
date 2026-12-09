#include "share/atspre_staload.hats"
staload "./g2.sats"

implement ipc_send_at_g2 {n}{i}{l} (pf, st | p, len, idx, v) = let
  prval MSGunsent () = st
 (* split at i+1 : [0,i+1) + [i+1,n) i+1 <= n i<n *)
  prval @(pfLH, pfTail) = array_v_split_at (pf | (idx + g1i2u (1)))
 (* [0,i+1) split at i : [0,i) + [i,i+1) *)
  prval @(pfL, pfM) = array_v_split_at (pfLH | idx)
 (* l+i*sizeof(int) *)
  val pi = ptr_add<int> (p, idx)
  val (e, r | q) = array_ptr_takeout (pfM | pi, g1i2u (0))
  val () = !q := v
  prval pfM1 = r (e)
  prval pfLH1 = array_v_unsplit (pfL, pfM1)
  prval pf1 = array_v_unsplit (pfLH1, pfTail)
in (pf1, SLOT (), MSGsent () | len) end
