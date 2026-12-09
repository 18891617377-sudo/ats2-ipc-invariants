#include "share/atspre_staload.hats"
(* A""
 ""****
 ""
 "" *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

viewtypedef buf (n: int) = @[byte][n]

(* "" st: msgst 0 *)
fun loose_send {n:int|n>=1}{l:addr}
  ( pf: buf n @ l | p: ptr l, len: int n )
  : (buf n @ l | msgst 1) = (pf | MSGsent ())

(* "" *)
fun double {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l | msgst 1) =
  let
    val (pf1 | st1) = loose_send (pf | p, len)
    val (pf2 | st2) = loose_send (pf1 | p, len)
  in
    (pf2 | st2)
  end
