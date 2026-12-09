 int n int n" = " *)
viewtypedef buf (n: int) = @[byte][n]

prfun send_len
  {n: int | n >= 1} {l: addr}
  ( pf: buf n @ l | p: ptr l, len: int n )
  : (buf n @ l | int n)

prfun recv_len
  {n: int | n >= 1} {l: addr}
  ( pf: buf n @ l, x: int n | p: ptr l )
  : (buf n @ l | int n)
