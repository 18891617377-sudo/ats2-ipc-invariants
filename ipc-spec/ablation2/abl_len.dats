#include "share/atspre_staload.hats"
(* len " len"" n"**** m
 n=5 len=4 rc=0 n

 note 1
 - ** + alloc** `fun`
 - ****ticket `prfun` `prfun`
 "prfun " "fun PMVerr" *)
dataview buf_ticket (n: int) = BUF_TICKET (n) of ()

fun send_len_abl
  {n: int | n >= 1} {m: int | m >= 1} {l: addr}
  ( pf: array_v (byte?, l, n) | p: ptr l, len: int m )
  : (array_v (byte?, l, n), buf_ticket n | int m) = (pf, BUF_TICKET () | len)

prfun consume_ticket .<>. {n: int} (t: buf_ticket n):<prf> void =
  let prval BUF_TICKET () = t in () end

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
 val (pf1, tk | n1) = send_len_abl (pf | p, 4) (* 4 n=5 *)
  prval () = consume_ticket (tk)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
  val _ = n1
in () end
