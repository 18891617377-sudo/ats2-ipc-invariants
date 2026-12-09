#include "share/atspre_staload.hats"
(* I4 A2-4 `msgst 0` send rc=1 0==1 *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()

fun send_once
  {s: int} (st: msgst 0 | x: int): (msgst 1 | int) = let
  prval MSGunsent () = st
in (MSGsent () | x) end

implement main0 () = let
  val (st1 | y1) = send_once (MSGunsent () | 1)
 val (st2 | y2) = send_once (st1 | 2) (* msgst 1 *)
  val () = (let prval MSGsent () = st2 in () end)
  val _ = y1
  val _ = y2
in () end
