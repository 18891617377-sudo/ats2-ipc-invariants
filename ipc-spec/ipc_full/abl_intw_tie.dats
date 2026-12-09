#include "share/atspre_staload.hats"
(* payload **** c n
 "payload(43,5) v=42""payload(42,4) n=5" rc=0 *)
dataview msgst (s:int) = | MSGunsent (0) of () | MSGsent (1) of ()

fun send_abl {n:int|n>=1}{c:int}{l:addr}
  ( pf: array_v (int?, l, n), st: msgst 0 | p: ptr l, len: int n, v: int c )
  : (array_v (int?, l, n), msgst 1 | int n, int c) = let
  prval MSGunsent () = st
  val (e, r | q) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !q := v
  prval pf1 = r (e)
in (pf1, MSGsent () | len, v) end

fun chain {l:addr} (pf: array_v (int?, l, 5), st: msgst 0 | p: ptr l): (array_v (int?, l, 5) | void) =
  let
 (* *)
    val (pf1, st1 | n1, v1) = send_abl (pf, st | p, 5, 42)
    val () = (let prval MSGsent () = st1 in () end)
    val _ = n1
    val _ = v1
  in (pf1 | ()) end
