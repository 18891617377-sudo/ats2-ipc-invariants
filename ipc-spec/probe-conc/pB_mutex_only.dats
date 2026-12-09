#include "share/atspre_staload.hats"
(* Bnote API mutex lock/unlock *)
staload "libats/SATS/athread.sats"
staload "libats/DATS/athread.dats"

implement main0 () = let
  val mtx = mutex_create_exn ()
  val (pf | ()) = mutex_lock (mtx)
  val () = println! ("MUTEX-LOCKED")
  val () = mutex_unlock (pf | mtx)
  val () = println! ("MUTEX-UNLOCKED")
in () end
