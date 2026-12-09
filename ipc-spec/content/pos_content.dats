#include "share/atspre_staload.hats"
(* 42 42 *)
staload "./content.sats"

prfun content_make {c:int} .<>. (x: int c):<prf> content c = CONTENT ()
fun send_c {n:int|n>=1}{c:int}{l:addr}
  ( pf: buf n @ l, pc: content c | p: ptr l, len: int n )
  : (buf n @ l, content c | msgst 1) = (pf, pc | MSGsent ())
fun recv_c {n:int|n>=1}{c:int}{l:addr}
  ( pf: buf n @ l, st: msgst 1, pc: content c | p: ptr l, len: int n )
  : (buf n @ l, content c | msgst 2) = (let prval MSGsent () = st in (pf, pc | MSGrecv ()) end)
fun expect42 (pc: content 42): void = let prval CONTENT () = pc in () end
fun done (st: msgst 2): void = let prval MSGrecv () = st in () end

fun transfer {n:int|n>=1}{l:addr}
  ( pf: buf n @ l | p: ptr l, len: int n )
  : (buf n @ l | void) =
  let
    prval pc0 = content_make (42)                       (* content 42 *)
    val (pf1, pc1 | st1) = send_c (pf, pc0 | p, len)
    val (pf2, pc2 | st2) = recv_c (pf1, st1, pc1 | p, len)
 val () = expect42 (pc2) (* c == 42 *)
    val () = done (st2)
  in
    (pf2 | ())
  end
