#include "share/atspre_staload.hats"
(* content content ** c** dataview
 43 rc=0"" *)
dataview content = CONTENT of ()
viewtypedef buf (n: int) = @[byte][n]
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

prfun content_make .<>. (x: int):<prf> content = CONTENT ()

fun send_c {n:int|n>=1}{l:addr}
  ( pf: buf n @ l, pc: content | p: ptr l, len: int n )
  : (buf n @ l, content | msgst 1) = (pf, pc | MSGsent ())

fun recv_c {n:int|n>=1}{l:addr}
  ( pf: buf n @ l, st: msgst 1, pc: content | p: ptr l, len: int n )
  : (buf n @ l, content | msgst 2) =
  (let prval MSGsent () = st in (pf, pc | MSGrecv ()) end)

fun expect43 (pc: content): void = let prval CONTENT () = pc in () end
fun done (st: msgst 2): void = let prval MSGrecv () = st in () end

(* rc=0 *)
fun misuse {n:int|n>=1}{l:addr} (pf: buf n @ l | p: ptr l, len: int n): (buf n @ l | void) =
  let
    prval pc0 = content_make (42)
    val (pf1, pc1 | st1) = send_c (pf, pc0 | p, len)
    val (pf2, pc2 | st2) = recv_c (pf1, st1, pc1 | p, len)
    val () = expect43 (pc2)
    val () = done (st2)
  in (pf2 | ()) end
