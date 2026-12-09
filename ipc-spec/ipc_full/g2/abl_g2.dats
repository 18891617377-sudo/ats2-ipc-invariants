#include "share/atspre_staload.hats"
(* G2 send slot i neg_g2
 = slot "" rc=0 *)
dataview msgst (s: int) = | MSGunsent (0) of () | MSGsent (1) of ()
dataview slot (i: int) = SLOT (i) of ()

fun send_noslot
  {n: int | n >= 1} {i: nat | i < n} {l: addr}
  ( pf: array_v (int?, l, n), st: msgst 0
  | p: ptr l, len: int n, idx: size_t i, v: int )
  : ( array_v (int?, l, n), msgst 1 | int n ) = let
  prval MSGunsent () = st
  prval @(pfLH, pfT) = array_v_split_at (pf | (idx + g1i2u (1)))
  prval @(pfL, pfM) = array_v_split_at (pfLH | idx)
  val pi = ptr_add<int> (p, idx)
  val (e, r | q) = array_ptr_takeout (pfM | pi, g1i2u (0))
  val () = !q := v
  prval pfM1 = r (e)
  prval pfLH1 = array_v_unsplit (pfL, pfM1)
  prval pf1 = array_v_unsplit (pfLH1, pfT)
in (pf1, MSGsent () | len) end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (pf1, st1 | n1) = send_noslot (pf, MSGunsent () | p, 5, g1i2u (2), 42)
 prval MSGsent () = st1 (* slot"" *)
  val () = array_ptr_free (pf1, pfgc | p)
  val _ = n1
in () end
