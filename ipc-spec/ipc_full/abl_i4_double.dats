#include "share/atspre_staload.hats"
(* I4 ****"" index
 dataview msgst 1"" rc=0
 **"msgst 0 "**
 " s`{s:int} msgst s`"
 index dataview pattern match **** *)
dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()

fun send_nochk (x: int): (msgst 1 | int) = (MSGsent () | x)

implement main0 () = let
  val (st1 | y1) = send_nochk (1)
 val (st2 | y2) = send_nochk (2) (* *)
  val () = (let prval MSGsent () = st1 in () end)
  val () = (let prval MSGsent () = st2 in () end)
  val _ = y1
  val _ = y2
in () end
