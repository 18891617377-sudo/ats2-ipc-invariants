#include "share/atspre_staload.hats"
staload "./len_mem.sats"
primplmnt send_len {n} {l} (pf | p, len) = (pf | len)
primplmnt recv_len {n} {l} (pf, x | p) = (pf | x)
