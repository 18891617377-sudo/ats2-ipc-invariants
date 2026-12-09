#include "share/atspre_staload.hats"
(* expect43 **** ignore 42
 43 rc=0""
 7.7 **** *)
staload "../len_mem/rw/rw_common.sats"

implement expect42 (x) = ()
implement expect43 (x) = ()

(* int *)
fun ignore {c:int} (x: int c): void = ()

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
  val (elem_pf, restore | p_at) = array_ptr_takeout (pf | p, g1i2u (0))
  val () = !p_at := 42
  val x = !p_at
 val () = ignore (x) (* 43 *)
  prval pf_arr = restore (elem_pf)
  val ((*freed*)) = array_ptr_free (pf_arr, pfgc | p)
in () end
