#include "share/atspre_staload.hats"
staload "./content.sats"

(* " c"" c" *)
prfun content_make {c:int} .<>. (x: int c):<prf> content c = CONTENT ()

(* + "" *)
fun send_c {n:int|n>=1}{c:int}{l:addr}
  ( pf: buf n @ l, pc: content c | p: ptr l, len: int n )
  : (buf n @ l, content c | msgst 1) = (pf, pc | MSGsent ())

(* ""** c** *)
fun recv_c {n:int|n>=1}{c:int}{l:addr}
  ( pf: buf n @ l, st: msgst 1, pc: content c | p: ptr l, len: int n )
  : (buf n @ l, content c | msgst 2) =
  (let prval MSGsent () = st in (pf, pc | MSGrecv ()) end)

(* 42 " 42" *)
fun expect42 (pc: content 42): void = let prval CONTENT () = pc in () end
