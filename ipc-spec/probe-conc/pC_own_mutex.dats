#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
%}

(* Cnote**** IPC
 libats/athread macOS pthread_spinlock_t test_nwaiter 9 errors
 " $extfcall pthread mutex/condvar"
 $UN.castvwtp0 libats/athread TCB " C-ABI " *)
staload UN = "prelude/SATS/unsafe.sats"

fun pmutex_new (): ptr = let
  typedef pmutex_t = $extype"pthread_mutex_t"
  val (pfat, pfgc | p) = ptr_alloc<pmutex_t> ()
  val err = $extfcall (int, "pthread_mutex_init", p, 0)
  val p2 = $UN.castvwtp0{ptr} ((pfat, pfgc | p))
in (if err = 0 then p2 else the_null_ptr) end

implement main0 () = let
  val m = pmutex_new ()
  val r1 = $extfcall (int, "pthread_mutex_lock", m)
  val () = println! ("OWN-MUTEX locked r=", r1)
  val r2 = $extfcall (int, "pthread_mutex_unlock", m)
  val () = println! ("OWN-MUTEX-OK unlock_r=", r2)
in () end
