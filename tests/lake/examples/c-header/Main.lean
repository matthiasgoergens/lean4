import Ffi
import FfiIR

def main : IO Unit := do
  IO.println (add 2 3)
  IO.println (mul 2 3)
  IO.println (viaPriv 7)
