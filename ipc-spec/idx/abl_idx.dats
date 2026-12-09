#include "share/atspre_staload.hats"
(* """" rc=0 *)
staload "./idx.sats"
implement put_elem {n}{i}{l} (pf | p, idx, v) = let
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val () = !q := v
  prval pf1 = r (e)
in (pf1 | ()) end
implement put_elem_dyn {n}{i}{l} (pf | p, idx, nsz, v) =
  if (idx < nsz) then let
    val (e, r | q) = array_ptr_takeout (pf | p, idx)
    val () = !q := v
    prval pf1 = r (e)
  in (pf1 | ()) end else (pf | ())

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<int> (asz)
 val (pf1 | ()) = put_elem_dyn (pf | p, g1i2u (5), asz, 7) (* 5 < 5 else *)
  val ((*freed*)) = array_ptr_free (pf1, pfgc | p)
in () end
