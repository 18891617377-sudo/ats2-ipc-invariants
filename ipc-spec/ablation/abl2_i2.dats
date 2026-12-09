#include "share/atspre_staload.hats"
(* I2I2 note****""
 rc=0 *)
datatype buf_nl (n: int) = BUF_NL of ()

fun dup2 {n:int} (x: buf_nl n): (buf_nl n, buf_nl n) = (x, x)
