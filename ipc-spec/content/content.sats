(* "" *)
dataview content (c: int) = CONTENT (c) of ()

viewtypedef buf (n: int) = @[byte][n]

dataview msgst (s: int) =
  | MSGunsent (0) of ()
  | MSGsent   (1) of ()
  | MSGrecv   (2) of ()
