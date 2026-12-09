#include "share/atspre_staload.hats"
(* I1
 ""****`!array_v`" pf"
 rc=0 **""** I1 *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()

(* pf *)
prfun send_borrow .<>. 
  {n: int | n >= 1} {i: nat | i < n} {l: addr}
  ( pf: !array_v (int?, l, n), st: msgst 0
  | p: ptr l, idx: size_t i, v: int
  ) :<prf> msgst 1 = let
  prval MSGunsent () = st
in MSGsent () end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  prval st1 = send_borrow (pf, MSGunsent () | p, g1i2u (2), 42)
 prval st2 = send_borrow (pf, MSGunsent () | p, g1i2u (2), 43) (* " pf" *)
  val () = (let prval MSGsent () = st1 in () end)
  val () = (let prval MSGsent () = st2 in () end)
  val ((*freed*)) = array_ptr_free (pf, pfgc | p)
in () end
