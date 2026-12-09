#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
#include <unistd.h>
#include <stdio.h>
#include <time.h>
static long pe_t0s = 0;
static long pe_nows (void) { struct timespec ts; clock_gettime(CLOCK_REALTIME, &ts); return ts.tv_sec*1000L + ts.tv_nsec/1000000L; }
static void pe_tags (const char *s) { if (!pe_t0s) pe_t0s = pe_nows(); printf("[%4ldms] %s\n", pe_nows()-pe_t0s, s); fflush(stdout); }
%}

(* E2note** + mutex + condvar condvar_wait signal **
 cvr1 = / signal wait
 cvr2 = **""** signal wait `athread` joinnote
 condvar join
 C `pe_tags` ATS println! *)
staload UN = "prelude/SATS/unsafe.sats"
staload "libats/SATS/athread.sats"
staload _ = "libats/DATS/athread.dats"
staload _ = "libats/DATS/athread_posix.dats"

fun tag (s: string): void = let val _ = $extfcall (void, "pe_tags", s) in () end
fun usleep_ms (ms: int): void = let val _ = $extfcall (int, "usleep", ms * 1000) in () end

implement main0 () = let
  val mtxv = mutex_create_exn ()
  val cvr1 = condvar_create_exn ()
  val cvr2 = condvar_create_exn ()
  val mp  = $UN.castvwtp0{ptr} (mtxv)
  val c1p = $UN.castvwtp0{ptr} (cvr1)
  val c2p = $UN.castvwtp0{ptr} (cvr2)
  val tidB = athread_create_cloptr_exn (llam () => let
      val m  = $UN.castvwtp1{mutex1} (mp)
      val c1 = $UN.castvwtp1{condvar1} (c1p)
      val c2 = $UN.castvwtp1{condvar1} (c2p)
      val (pf | ()) = mutex_lock (m)
      val () = tag ("B-LOCKED")
      val () = tag ("B-ENTER-WAIT")
 val () = condvar_wait (pf | c1, m) (* signal *)
      val () = tag ("B-RETURNED-FROM-WAIT")
      val () = mutex_unlock (pf | m)
      val () = tag ("WAKE-OK")
 (* ""join *)
      val (pf2 | ()) = mutex_lock (m)
      val () = condvar_signal (c2)
      val () = mutex_unlock (pf2 | m)
    in () end)
 (* 300ms B park signal *)
  val () = usleep_ms (300)
  val m2  = $UN.castvwtp1{mutex1} (mp)
  val C1  = $UN.castvwtp1{condvar1} (c1p)
  val C2  = $UN.castvwtp1{condvar1} (c2p)
  val (pf3 | ()) = mutex_lock (m2)
  val () = tag ("A-GOT-MUTEX (B released it inside wait)")
  val () = condvar_signal (C1)
  val () = tag ("A-SIGNALED")
  val () = mutex_unlock (pf3 | m2)
 (* join B *)
  val (pf4 | ()) = mutex_lock (m2)
  val () = condvar_wait (pf4 | C2, m2)
  val () = mutex_unlock (pf4 | m2)
  val () = tag ("CONDVAR-WAIT-OK")
  val _ = tidB
in () end
