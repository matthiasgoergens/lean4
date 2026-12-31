module

import all ModuleBad

public def main (args : List String) : IO Unit := do
  IO.println s!"{good} {goodList} {goodUInt8} {goodUInt64} {goodFloat} {exportedGood} {initialized}"
  (← IO.getStdout).flush
  match args with
  | ["privateBad"] => IO.println s!"{privateBad}"
  | _ => IO.println "end"
