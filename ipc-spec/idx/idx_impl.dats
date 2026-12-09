#include "share/atspre_staload.hats"
staload "./idx.sats"

implement put_elem {n}{i}{l} (pf | p, idx, v) = let
  val (e, r | q) = array_ptr_takeout (pf | p, idx)
  val () = !q := v
  prval pf1 = r (e)
in (pf1 | ()) end

(* idx **** `if (idx < nsz)` i < n *)
implement put_elem_dyn {n}{i}{l} (pf | p, idx, nsz, v) =
  if (idx < nsz) then let
    val (e, r | q) = array_ptr_takeout (pf | p, idx)
    val () = !q := v
    prval pf1 = r (e)
  in (pf1 | ()) end
  else (pf | ())
