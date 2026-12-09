 array_ptr_takeoutprelude/SATS/array.sats:267-277
 {a:vt0p}{l}{n}{i:nat|i<n} ( array_v (INV(a), l, n) | ptr l, size_t i ) ->
 size_t = size1_tbasics_sta.sats:326sizeLt n = g1uintLt(size_kind, n):333
 "" *)

fun put_elem
  {n: int | n >= 1} {i: nat | i < n} {l: addr}
  ( pf: array_v (int?, l, n) | p: ptr l
  , idx: size_t i
  , v: int
  ) : (array_v (int?, l, n) | void)

(* idx `idx < nsz` i < n *)
fun put_elem_dyn
  {n: int | n >= 1} {i: nat} {l: addr}
  ( pf: array_v (int?, l, n) | p: ptr l
  , idx: size_t i
  , nsz: size_t n
  , v: int
  ) : (array_v (int?, l, n) | void)
