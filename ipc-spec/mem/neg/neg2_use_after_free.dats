#include "share/atspre_staload.hats"
(* I3-b/ *)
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
  val ((*freed*)) = array_ptr_free (pf, pfgc | p)
 val (pf1 | st1) = send (pf | p) (* pf free *)
in
  let prval MSGsent () = st1 in () end
end
