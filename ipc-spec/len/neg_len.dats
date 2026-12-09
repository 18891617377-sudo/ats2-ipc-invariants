#include "share/atspre_staload.hats"
(* n=5 n=4 *)
staload "./len.sats"

implement send_len {n} {l} (pf | p, len) = (pf | len)
implement recv_len {n} {l} (pf, x | p) = (pf | x)

fun expect4 (x: int 4): void = ()

fun chain5_bad {l:addr} (pf: buf 5 @ l | p: ptr l, len: int 5): (buf 5 @ l | void) =
  let
    val (pf1 | n1) = send_len (pf | p, len)
    val (pf2 | n2) = recv_len (pf1, n1 | p)
    val () = expect4 (n2)
  in
    (pf2 | ())
  end
