#include "share/atspre_staload.hats"
(* A'""AP-3
 st: msgst 0 "" *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

viewtypedef buf (n: int) = @[byte][n]

fun loose_send {n:int|n>=1}{l:addr}
  ( pf: buf n @ l | p: ptr l, len: int n )
  : (buf n @ l | msgst 1) = (pf | MSGsent ())

(* "" *)
fun drop1 (st: msgst 1): void = let prval MSGsent () = st in () end

fun double {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l | msgst 1) =
  let
    val (pf1 | st1) = loose_send (pf | p, len)
 val () = drop1 (st1) (* AP-3 *)
    val (pf2 | st2) = loose_send (pf1 | p, len)
  in
    (pf2 | st2)
  end
