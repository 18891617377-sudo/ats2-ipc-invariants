#include "share/atspre_staload.hats"
(* len_mem " len""array_v n"****{n}{m}
 7.7 4 **** *)
fun send_len_abl
  {n: int | n >= 1} {m: int | m >= 1} {l: addr}
  ( pf: array_v (byte?, l, n) | p: ptr l, len: int m )
  : (array_v (byte?, l, n) | int m) = (pf | len)

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)          (* array_v (byte?, l, 5) *)
 val (pf1 | n1) = send_len_abl (pf | p, 4) (* 4 n=5 *)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
 val _ = n1 (* *)
in () end
