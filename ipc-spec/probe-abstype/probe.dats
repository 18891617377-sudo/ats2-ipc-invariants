#include "share/atspre_staload.hats"
(* abstype v2 " abstype" codegen *)
abstype buf_nl (n: int)

fun make_buf {n: int | n >= 1} (): buf_nl n
fun use_buf  {n: int | n >= 1} (b: buf_nl n): void

implement main0 () = ()
