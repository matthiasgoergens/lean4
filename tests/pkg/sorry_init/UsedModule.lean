module

import all Lib.ModuleBad

public def main (args : List String) : IO Unit := do
  IO.println "start"
  (← IO.getStdout).flush
  match args with
  | ["moduleBad"] => IO.println s!"{moduleBad}"
  | ["privateBad"] => IO.println s!"{privateBad}"
  | ["getPrivateBad"] => IO.println s!"{getPrivateBad 1}"
  | _ => IO.println "end"
