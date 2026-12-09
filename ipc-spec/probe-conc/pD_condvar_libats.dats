#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
%}

(* D'note**libats** condvar macOS create / signal / broadcast / vt_destroy
 **** condvar_wait - + mutex *)
staload "libats/SATS/athread.sats"
staload _ = "libats/DATS/athread.dats"
staload _ = "libats/DATS/athread_posix.dats"

implement main0 () = let
  val cvr = condvar_create_exn ()
  val () = condvar_signal (cvr)
  val () = condvar_broadcast (cvr)
  val () = println! ("LIBATS-CONDVAR-OK")
in () end
