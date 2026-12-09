#include "share/atspre_staload.hats"
datatype buf_int = BUF_INT of ()
fun use (b: buf_int): void = let val BUF_INT () = b in () end
implement main0 () = use (BUF_INT ())
