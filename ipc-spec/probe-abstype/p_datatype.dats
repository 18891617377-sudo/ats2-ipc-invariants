#include "share/atspre_staload.hats"
datatype buf_nl (n: int) = BUF_NL of ()
fun use {n:int|n>=1} (b: buf_nl n): void = let val BUF_NL () = b in () end
implement main0 () = use {5} (BUF_NL ())
