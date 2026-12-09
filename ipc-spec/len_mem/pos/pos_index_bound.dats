#include "share/atspre_staload.hats"
   ---------------------------------------------------------------------------
 ****i=0 < n=5 ****
 array_v (byte?, l, n)
 ../rw/pos_rw.dats pos_read_write.dats
 2026-11-09 pos_index_bound.datsnote
   --------------------------------------------------------------------------- *)
staload "./../len_mem.sats"

implement main0 () = let
  val asz = g1i2u (5)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
  val (elem_pf, restore | p_at) = array_ptr_takeout (pf | p, g1i2u (0))
  prval pf_arr = restore (elem_pf)
  val ((*freed*)) = array_ptr_free (pf_arr, pfgc | p)
in () end
