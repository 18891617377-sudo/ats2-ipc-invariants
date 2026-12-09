#include "share/atspre_staload.hats"
(* ****send send recv recv ****
 "" recv takeout
 rc=1"" 42==43 note *)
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

fun expect42 (x: int 42): void = ()

(* + ** takeout ** *)
fun recv_chk42
  {n: int | n >= 1} {j: nat | j < n} {l: addr}
  ( pf: array_v (int?, l, n), sl: slot j, st: msgst 1
  | p: ptr l, idx: size_t j
  ) : (array_v (int?, l, n), slot j, msgst 2 | void) = let
  prval MSGsent () = st
  prval SLOT () = sl
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val x = !q
 val () = expect42 (x) (* *)
  prval pf1 = r (e)
in (pf1, SLOT (), MSGrecv () | ()) end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (pf1, sl1, st1 | n1) = ipc_send_at (pf, MSGunsent () | p, 5, g1i2u (2), 42)
  val (pf2, sl2, st2 | ()) = recv_chk42 (pf1, sl1, st1 | p, g1i2u (2))
  val () = (let prval SLOT () = sl2 in () end)
  val () = (let prval MSGrecv () = st2 in () end)
  val ((*freed*)) = array_ptr_free (pf2, pfgc | p)
  val _ = n1
in () end
