#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
%}

(* B'note libats mutex macOS ****//
 note `pB_mutex_only.dats` 12 errors ****note
 staload `athread.dats` `_exn` **** staload `athread_posix.dats`
 `mutex_create/lock/unlock` C `PMVtmpltcstmat[0](mutex_lock<>)`
 libats `.dats` C TU `%{^ #include <pthread.h> %}`
 test_nwaiter.dats 810
 ** spin**spin macOS `pthread_spinlock_t`
 `spin_*` test_nwaiter *)
staload "libats/SATS/athread.sats"
staload _ = "libats/DATS/athread.dats"
staload _ = "libats/DATS/athread_posix.dats"

implement main0 () = let
  val mtx = mutex_create_exn ()
  val (pf | ()) = mutex_lock (mtx)
  val () = println! ("LIBATS-MUTEX locked")
  val () = mutex_unlock (pf | mtx)
  val () = println! ("LIBATS-MUTEX-OK")
in () end
