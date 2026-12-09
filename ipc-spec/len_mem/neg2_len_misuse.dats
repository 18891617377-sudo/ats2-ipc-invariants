#include "share/atspre_staload.hats"
(* 2 4 *)
staload "./len_mem.sats"

primplmnt send_len {n} {l} (pf | p, len) = (pf | len)
primplmnt recv_len {n} {l} (pf, x | p) = (pf | x)

fun expect5 (x: int 5): void = ()

fun expect4 (x: int 4): void = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
  prval (pf1 | n1) = send_len (pf | p, 5)
  prval (pf2 | n2) = recv_len (pf1, n1 | p)
 val () = expect4 (n2) (* 5 *)
  val ((*freed*)) = array_ptr_free (pf2, pfgc | p)
in () end
