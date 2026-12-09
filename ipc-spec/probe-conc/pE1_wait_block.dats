#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
#include <unistd.h>
%}

(* E1note**libats condvar_wait **
 mutex + condvar lock condvar_wait** signal**
 **** wait `timeout` rb
 `condvar_wait` `!locked_v(l)` mutex_lock *)
staload "libats/SATS/athread.sats"
staload _ = "libats/DATS/athread.dats"
staload _ = "libats/DATS/athread_posix.dats"

implement main0 () = let
  val mtx = mutex_create_exn ()
  val cvr = condvar_create_exn ()
  val (pf | ()) = mutex_lock (mtx)
  val () = println! ("E1-LOCKED")
 val () = condvar_wait (pf | cvr, mtx) (* signal *)
  val () = mutex_unlock (pf | mtx)
  val () = println! ("E1-WAKE-IMPOSSIBLE")
in () end
