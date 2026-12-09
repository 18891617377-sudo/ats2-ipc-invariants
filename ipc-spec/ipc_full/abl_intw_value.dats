#include "share/atspre_staload.hats"
(* payload ** c** "payload 43 / v 42" rc=0 *)
viewtypedef buf (n:int) = @[int][n]
dataview msgst (s:int) = | MSGunsent (0) of () | MSGsent (1) of ()
dataview payload_n (n: int) = PAYLOAD_N (n) of ()

prfun payload_n_make {n:int} .<>. (len: int n):<prf> payload_n (n) = PAYLOAD_N ()

fun send_abl {n:int|n>=1}{c:int}{l:addr}
  ( pf: array_v (int?, l, n), pl: payload_n n, st: msgst 0 | p: ptr l, len: int n, v: int c )
  : (array_v (int?, l, n), payload_n n, msgst 1 | int n, int c) = let
  prval MSGunsent () = st
  prval PAYLOAD_N () = pl
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, PAYLOAD_N (), MSGsent () | len, v) end

fun chain {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
 prval pl = payload_n_make (5) (* c *)
    val (pf1, pl1, st1 | n1, v1) = send_abl (pf, pl, st | p, 5, 42)
    val () = (let prval PAYLOAD_N () = pl1 in () end)
    val () = (let prval MSGsent () = st1 in () end)
    val _ = n1
    val _ = v1
  in (pf1 | ()) end
