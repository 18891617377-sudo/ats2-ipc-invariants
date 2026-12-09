#include "share/atspre_staload.hats"
(* v2payload ** c n** c **** 42
 neg_len.dats = n c n=5state
 rc=0 *)
dataview msgst (s:int) = | MSGunsent (0) of () | MSGsent (1) of ()
dataview payload_c (c: int) = PAYLOAD_C (c) of ()

prfun payload_c_make {c:int} .<>. (v: int c):<prf> payload_c (c) = PAYLOAD_C ()

fun send_abl {n:int|n>=1}{c:int}{l:addr}
  ( pf: array_v (int?, l, n), pl: payload_c c, st: msgst 0 | p: ptr l, len: int n, v: int c )
  : (array_v (int?, l, n), payload_c c, msgst 1 | int n, int c) = let
  prval MSGunsent () = st
  prval PAYLOAD_C () = pl
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, PAYLOAD_C (), MSGsent () | len, v) end

fun chain {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
 prval pl = payload_c_make (42) (* c *)
    val (pf1, pl1, st1 | n1, v1) = send_abl (pf, pl, st | p, 5, 42)
    val () = (let prval PAYLOAD_C () = pl1 in () end)
    val () = (let prval MSGsent () = st1 in () end)
    val _ = n1
    val _ = v1
  in (pf1 | ()) end
