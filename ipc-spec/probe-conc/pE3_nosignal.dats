#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
#include <unistd.h>
#include <stdio.h>
#include <time.h>
static long pe_t0b = 0;
static long pe_nowb (void) { struct timespec ts; clock_gettime(CLOCK_REALTIME, &ts); return ts.tv_sec*1000L + ts.tv_nsec/1000000L; }
static void pe_tagb (const char *s) { if (!pe_t0b) pe_t0b = pe_nowb(); printf("[%4ldms] %s\n", pe_nowb()-pe_t0b, s); fflush(stdout); }
%}

(* E3note** signal** "" E2
 cvr1 = ** signal**cvr2 = ""
 cvr1 signal cvr2 ** cvr2** alarm rc=142
 " WAKE-OK"** park **"" *)
staload UN = "prelude/SATS/unsafe.sats"
staload "libats/SATS/athread.sats"
staload _ = "libats/DATS/athread.dats"
staload _ = "libats/DATS/athread_posix.dats"

fun tag (s: string): void = let val _ = $extfcall (void, "pe_tagb", s) in () end
fun usleep_ms (ms: int): void = let val _ = $extfcall (int, "usleep", ms * 1000) in () end

implement main0 () = let
  val mtxv = mutex_create_exn ()
  val cvr1 = condvar_create_exn ()
  val cvr2 = condvar_create_exn ()
  val mp = $UN.castvwtp0{ptr} (mtxv)
  val c1p = $UN.castvwtp0{ptr} (cvr1)
  val c2p = $UN.castvwtp0{ptr} (cvr2)
  val tidB = athread_create_cloptr_exn (llam () => let
      val m = $UN.castvwtp1{mutex1} (mp)
      val c1 = $UN.castvwtp1{condvar1} (c1p)
      val c2 = $UN.castvwtp1{condvar1} (c2p)
      val (pf | ()) = mutex_lock (m)
      val () = tag ("B-WAIT-ON-CVR1")
 val () = condvar_wait (pf | c1, m) (* signal *)
 val () = tag ("WAKE-OK") (* **** *)
      val () = mutex_unlock (pf | m)
      val () = let
        val (pf2 | ()) = mutex_lock (m)
 val () = condvar_signal (c2) (* *)
        val () = mutex_unlock (pf2 | m)
      in () end
    in () end)
  val () = usleep_ms (300)
  val m2 = $UN.castvwtp1{mutex1} (mp)
  val C2 = $UN.castvwtp1{condvar1} (c2p)
  val (pf2 | ()) = mutex_lock (m2)
  val () = tag ("A-WAITING-FOR-CHILD (never signaled => must hang)")
  val () = condvar_wait (pf2 | C2, m2)
  val () = tag ("A-DONE (must NOT appear)")
  val () = mutex_unlock (pf2 | m2)
  val _ = tidB
in () end
