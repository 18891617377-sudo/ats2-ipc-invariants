(* int n array_v (byte?, l, n) n
 prelude/SATS/array.sats array_ptr_alloc / array_ptr_free
 knowledge/source-code/ats-idioms.md#A-4 *)
prfun send_len
  {n: int | n >= 1} {l: addr}
  ( pf: array_v (byte?, l, n) | p: ptr l, len: int n )
  : (array_v (byte?, l, n) | int n)

prfun recv_len
  {n: int | n >= 1} {l: addr}
  ( pf: array_v (byte?, l, n), x: int n | p: ptr l )
  : (array_v (byte?, l, n) | int n)
