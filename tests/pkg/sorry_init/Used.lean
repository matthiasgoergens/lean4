import Lib.Bad

def derived : Nat := bad + 1

def main (args : List String) : IO Unit := do
  IO.println "start"
  (← IO.getStdout).flush
  match args with
  | ["bad"] => IO.println s!"{bad}"
  | ["badUInt8"] => IO.println s!"{badUInt8}"
  | ["derived"] => IO.println s!"{derived}"
  | _ => IO.println "end"
