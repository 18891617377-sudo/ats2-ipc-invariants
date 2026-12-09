#include "share/atspre_staload.hats"
(* I3-a array_v *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()

fun send {l:addr}{n:int}
  ( pf: array_v (byte?, l, n) | p: ptr l )
  : (array_v (byte?, l, n) | msgst 1) = (pf | MSGsent ())

fun recv {l:addr}{n:int}
  ( pf: array_v (byte?, l, n), st: msgst 1 | p: ptr l )
  : (array_v (byte?, l, n) | msgst 2) = (let prval MSGsent () = st in (pf | MSGrecv ()) end)

fun done (st: msgst 2): void = let prval MSGrecv () = st in () end

implement main0 () = let
  val asz = g1i2u (4)
  val (pf, pfgc | p) = array_ptr_alloc<byte> (asz)
  val (pf1 | st1) = send (pf | p)
  val (pf2 | st2) = recv (pf1, st1 | p)
  val () = done (st2)
in
 () (* pf2 pfgc *)
end
