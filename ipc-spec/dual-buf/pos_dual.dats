#include "share/atspre_staload.hats"
(* notenote-
 A 42/43/44 ipc_send_dual B 0/0/0 ipc_recv_dual
 3 + 012 +
 B 0 42/43/44 **** *)
staload "./dual.sats"

(* array_ptr_tabulate "" 0
 alloc `int?`top intnote *)
implement array_tabulate$fopr<int> (i: size_t): int = 0

implement ipc_send_dual (pf_s, pf_r, st | p_s, p_r, len) = let
  prval MSGunsent () = st
 (* 0A B *)
  val (ea0, ra0 | qa0) = array_ptr_takeout (pf_s | p_s, g1i2u (0))
  val v0 = !qa0
  prval pfs1 = ra0 (ea0)
  val (eb0, rb0 | qb0) = array_ptr_takeout (pf_r | p_r, g1i2u (0))
  val () = !qb0 := v0
  prval pfr1 = rb0 (eb0)
 (* 1 *)
  val (ea1, ra1 | qa1) = array_ptr_takeout (pfs1 | p_s, g1i2u (1))
  val v1 = !qa1
  prval pfs2 = ra1 (ea1)
  val (eb1, rb1 | qb1) = array_ptr_takeout (pfr1 | p_r, g1i2u (1))
  val () = !qb1 := v1
  prval pfr2 = rb1 (eb1)
 (* 2 *)
  val (ea2, ra2 | qa2) = array_ptr_takeout (pfs2 | p_s, g1i2u (2))
  val v2 = !qa2
  prval pfs3 = ra2 (ea2)
  val (eb2, rb2 | qb2) = array_ptr_takeout (pfr2 | p_r, g1i2u (2))
  val () = !qb2 := v2
  prval pfr3 = rb2 (eb2)
in (pfs3, pfr3, MSGsent () | len) end

implement ipc_recv_dual (pf_r, st | p_r, len) = let
  prval MSGsent () = st
 (* takeout note *)
  val (eb0, rb0 | qb0) = array_ptr_takeout (pf_r | p_r, g1i2u (0))
  val b0 = !qb0
  prval pfr1 = rb0 (eb0)
  val (eb1, rb1 | qb1) = array_ptr_takeout (pfr1 | p_r, g1i2u (1))
  val b1 = !qb1
  prval pfr2 = rb1 (eb1)
  val (eb2, rb2 | qb2) = array_ptr_takeout (pfr2 | p_r, g1i2u (2))
  val b2 = !qb2
  prval pfr3 = rb2 (eb2)
in (pfr3, MSGrecv () | len, b0, b1, b2) end

implement main0 () = let
 val (pf_s0, pfgc_s | p_s) = array_ptr_tabulate<int> (g1i2u (3)) (* A0/0/0 *)
 val (pf_r0, pfgc_r | p_r) = array_ptr_tabulate<int> (g1i2u (3)) (* B0/0/0 *)
 (* A 42/43/44 fun TYPERASE *)
  val (ea0, ra0 | qa0) = array_ptr_takeout (pf_s0 | p_s, g1i2u (0))
  val () = !qa0 := 42
  prval pf_s1 = ra0 (ea0)
  val (ea1, ra1 | qa1) = array_ptr_takeout (pf_s1 | p_s, g1i2u (1))
  val () = !qa1 := 43
  prval pf_s2 = ra1 (ea1)
  val (ea2, ra2 | qa2) = array_ptr_takeout (pf_s2 | p_s, g1i2u (2))
  val () = !qa2 := 44
  prval pf_s3 = ra2 (ea2)
  val (pfs, pfr, st1 | n1) = ipc_send_dual (pf_s3, pf_r0, MSGunsent () | p_s, p_r, 3)
  val (pfr2, st2 | n2, b0, b1, b2) = ipc_recv_dual (pfr, st1 | p_r, n1)
  prval MSGrecv () = st2
  val () = (if (n2 = 3) && (b0 = 42) && (b1 = 43) && (b2 = 44)
            then println! ("DUAL-OK b0=", b0, " b1=", b1, " b2=", b2)
            else println! ("DUAL-FAIL b0=", b0, " b1=", b1, " b2=", b2))
  val () = array_ptr_free (pfs, pfgc_s | p_s)
  val () = array_ptr_free (pfr2, pfgc_r | p_r)
in () end
