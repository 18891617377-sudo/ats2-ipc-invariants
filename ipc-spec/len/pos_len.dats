#include "share/atspre_staload.hats"
(* n=5 5 *)
staload "./len.sats"

primplmnt send_len {n} {l} (pf | p, len) = (pf | len)
primplmnt recv_len {n} {l} (pf, x | p) = (pf | x)

prfun expect5 .<>. (x: int 5):<prf> void = ()

fun chain5 {l:addr} (pf: buf 5 @ l | p: ptr l, len: int 5): (buf 5 @ l | void) =
  let
    prval (pf1 | n1) = send_len (pf | p, len)
    prval (pf2 | n2) = recv_len (pf1, n1 | p)
    prval () = expect5 (n2)
  in
    (pf2 | ())
  end
