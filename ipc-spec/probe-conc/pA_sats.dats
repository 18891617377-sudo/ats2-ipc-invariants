#include "share/atspre_staload.hats"
(* note API ****
 ATS libats spin / mutex / condvar GMP + macOS
 staload / / *)
staload "libats/SATS/athread.sats"
staload "libats/DATS/athread.dats"

implement main0 () = let
  val mtx = mutex_create_exn ()
  val (pf | ()) = mutex_lock (mtx)
  val () = println! ("MUTEX-LOCKED")
  val () = mutex_unlock (pf | mtx)
  val () = println! ("MUTEX-UNLOCKED")
  val spn = spin_create_exn ()
  val (pf2 | ()) = spin_lock (spn)
  val () = spin_unlock (pf2 | spn)
  val cvr = condvar_create ()
  val () = condvar_signal (cvr)
  val () = println! ("SPIN-CONDVAR-OK")
in () end
