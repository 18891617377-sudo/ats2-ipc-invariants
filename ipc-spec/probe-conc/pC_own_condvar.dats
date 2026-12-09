#include "share/atspre_staload.hats"

%{^
#include <pthread.h>
%}

(* C'note 3**** condvar $extfcall pthread_cond_*
 API ****init / signal / broadcast / destroy
 **/** *)
staload UN = "prelude/SATS/unsafe.sats"

fun pcond_new (): ptr = let
  typedef pcond_t = $extype"pthread_cond_t"
  val (pfat, pfgc | p) = ptr_alloc<pcond_t> ()
  val err = $extfcall (int, "pthread_cond_init", p, 0)
  val p2 = $UN.castvwtp0{ptr} ((pfat, pfgc | p))
in (if err = 0 then p2 else the_null_ptr) end

implement main0 () = let
  val c = pcond_new ()
  val () = println! ("OWN-CONDVAR created ")
  val r1 = $extfcall (int, "pthread_cond_signal", c)
  val r2 = $extfcall (int, "pthread_cond_broadcast", c)
  val r3 = $extfcall (int, "pthread_cond_destroy", c)
  val () = println! ("OWN-CONDVAR-OK signal=", r1, " broadcast=", r2, " destroy=", r3)
in () end
