#include "share/atspre_staload.hats"
dataview buf_nl (n: int) = BUF_NL (n) of ()
fun use {n:int|n>=1} (b: buf_nl n): void = let prval BUF_NL () = b in () end
implement main0 () = use {5} (BUF_NL ())
