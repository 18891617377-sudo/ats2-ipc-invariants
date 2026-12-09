#include "share/atspre_staload.hats"
(* slot i recv_at_abl ipc_at.sats
 rc=0neg_at_oob
 `array_ptr_takeout` `{i:nat|i<n}` *)
staload "./ipc_at.sats"

implement ipc_send_at {n}{i}{l} (pf, st | p, len, idx, v) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val () = !q := v
  prval pf1 = r (e)
in (pf1, SLOT (), MSGsent () | len) end

implement ipc_recv_at {n}{i}{l} (pf, sl, st | p, len, idx) = let
  prval MSGsent () = st
  prval SLOT () = sl
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, SLOT (), MSGrecv () | len) end

(* slot *)
fun recv_at_abl
  {n: int | n >= 1} {j: nat | j < n} {l: addr}
  ( pf: array_v (int?, l, n), st: msgst 1
  | p: ptr l, len: int n, idx: size_t j
  ) : (array_v (int?, l, n), msgst 2 | int n) = let
  prval MSGsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val x = !q
  prval pf1 = r (e)
  val _ = x
in (pf1, MSGrecv () | len) end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (pf1, sl1, st1 | n1) = ipc_send_at (pf, MSGunsent () | p, 5, g1i2u (2), 42)
 val (pf2, st2 | n2) = recv_at_abl (pf1, st1 | p, n1, g1i2u (3)) (* 3 != 2 *)
  val () = (let prval SLOT () = sl1 in () end)
  val () = (let prval MSGrecv () = st2 in () end)
  val ((*freed*)) = array_ptr_free (pf2, pfgc | p)
  val _ = n2
in () end
