#include "share/atspre_staload.hats"
(* I1""****""
 rc=0"" *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

viewtypedef buf (n: int) = @[byte][n]

(* pf *)
prfun send_nolin {n:int|n>=1}{l:addr} .<>. (p: ptr l, len: int n):<prf> msgst 1 = MSGsent ()

fun misuse {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l | msgst 1) =
  let
 prval st = send_nolin (p, len) (* pf *)
  in
 (pf | st) (* pf *)
  end
