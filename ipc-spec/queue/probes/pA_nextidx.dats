#include "share/atspre_staload.hats"
(* A [k:nat|k<n] size_t k *)
fun next_idx {n:int | n >= 1} {i:nat | i < n}
  (i: size_t i, nsz: size_t n) : [k:nat | k < n] size_t k =
  if (i + g1i2u (1) < nsz) then (i + g1i2u (1)) else g1i2u (0)

implement main0 () = let
  val nsz = g1i2u (3)
  val k0 = next_idx (g1i2u (0), nsz)
  val k1 = next_idx (g1i2u (1), nsz)
 val k2 = next_idx (g1i2u (2), nsz) (* 2+1 == 3 0 *)
  val () = println! ("k=", k0, ",", k1, ",", k2)
in () end
