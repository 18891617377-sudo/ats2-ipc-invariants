(* queue.sats IPC notenote
 n push tail pop head next_idx ****

 tail < nhead < ntakeout
 push count < n****pop count > 0****
 push size_t (count+1)pop size_t (count-1)
 **** count = (tail - head + n) mod n
 ""probes/pB_gap_no_mod_eq.dats
 note

 count indexed size_t **** `dataview queue_state(count,n)`
 dataview ****`QUEUE ()` count
 `count:nat` `unsolved constraint: ?k >= 0`
 EMPTY/PARTIAL/FULL `QUEUE_PARTIAL(n,n)` **/**
 note ""**indexed size_t count** *)

(* < n *)
fun next_idx {n: int | n >= 1} {i: nat | i < n}
  ( i: size_t i, nsz: size_t n ) : [k: nat | k < n] size_t k

fun queue_push
  { n: int | n >= 1 }
 { count: nat | count < n } (* count==n *)
  { tail: nat | tail < n }
  { l: addr }
 ( pf: array_v (int, l, n) (* note *)
  | p: ptr l
  , cnt: size_t count, tail: size_t tail, nsz: size_t n, v: int
  ) : ( array_v (int, l, n)
 | [k: nat | k < n] size_t k (* tail *)
 , size_t (count + 1) ) (* count *)

fun queue_pop
  { n: int | n >= 1 }
 { count: nat | count > 0 } (* count==0 *)
  { head: nat | head < n }
  { l: addr }
  ( pf: array_v (int, l, n)
  | p: ptr l
  , cnt: size_t count, head: size_t head, nsz: size_t n
  ) : ( array_v (int, l, n)
 | [k: nat | k < n] size_t k (* head *)
 , size_t (count - 1) (* count *)
 , int ) (* *)
