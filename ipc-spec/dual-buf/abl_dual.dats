#include "share/atspre_staload.hats"
(* notenote**** A B n1 / n2
 = 3 01
 neg_dual_len.dats " 3 5 " **rc=0** *)
staload "./dual.sats"

implement array_tabulate$fopr<int> (i: size_t): int = 0

(* {n1}/{n2} *)
fun ipc_send_dual_abl
  {n1, n2: int | n1 >= 3; n2 >= 3} {l1, l2: addr}
  ( pf_s: array_v (int, l1, n1)
  , pf_r: array_v (int, l2, n2)
  , st: msgst 0
  | p_s: ptr l1, p_r: ptr l2, len: int n1
  ) : (array_v (int, l1, n1), array_v (int, l2, n2), msgst 1 | int n1) = let
  prval MSGunsent () = st
  val (ea0, ra0 | qa0) = array_ptr_takeout (pf_s | p_s, g1i2u (0))
  val v0 = !qa0
  prval pfs1 = ra0 (ea0)
  val (eb0, rb0 | qb0) = array_ptr_takeout (pf_r | p_r, g1i2u (0))
  val () = !qb0 := v0
  prval pfr1 = rb0 (eb0)
  val (ea1, ra1 | qa1) = array_ptr_takeout (pfs1 | p_s, g1i2u (1))
  val v1 = !qa1
  prval pfs2 = ra1 (ea1)
  val (eb1, rb1 | qb1) = array_ptr_takeout (pfr1 | p_r, g1i2u (1))
  val () = !qb1 := v1
  prval pfr2 = rb1 (eb1)
  val (ea2, ra2 | qa2) = array_ptr_takeout (pfs2 | p_s, g1i2u (2))
  val v2 = !qa2
  prval pfs3 = ra2 (ea2)
  val (eb2, rb2 | qb2) = array_ptr_takeout (pfr2 | p_r, g1i2u (2))
  val () = !qb2 := v2
  prval pfr3 = rb2 (eb2)
in (pfs3, pfr3, MSGsent () | len) end

implement main0 () = let
 val (pf_s0, pfgc_s | p_s) = array_ptr_tabulate<int> (g1i2u (3)) (* A3 *)
 val (pf_r0, pfgc_r | p_r) = array_ptr_tabulate<int> (g1i2u (5)) (* B5 *)
  val (ea0, ra0 | qa0) = array_ptr_takeout (pf_s0 | p_s, g1i2u (0))
  val () = !qa0 := 42
  prval pf_s1 = ra0 (ea0)
  val (ea1, ra1 | qa1) = array_ptr_takeout (pf_s1 | p_s, g1i2u (1))
  val () = !qa1 := 43
  prval pf_s2 = ra1 (ea1)
  val (ea2, ra2 | qa2) = array_ptr_takeout (pf_s2 | p_s, g1i2u (2))
  val () = !qa2 := 44
  prval pf_s3 = ra2 (ea2)
  val (pfs, pfr, st1 | n1) = ipc_send_dual_abl (pf_s3, pf_r0, MSGunsent () | p_s, p_r, 3)
  prval MSGsent () = st1
  val () = println! ("ABL-OK n=", n1)
  val () = array_ptr_free (pfs, pfgc_s | p_s)
  val () = array_ptr_free (pfr, pfgc_r | p_r)
in () end
