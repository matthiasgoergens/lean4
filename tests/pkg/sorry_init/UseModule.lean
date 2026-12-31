module

import ModuleBad

public def main (args : List String) : IO Unit := do
  IO.println s!"{good} {goodList} {goodUInt8} {goodUInt64} {goodFloat} {exportedGood} {initialized}"
  (← IO.getStdout).flush
  match args with
  | ["moduleBad"] => IO.println s!"{moduleBad}"
  | ["inlinePrivateBad"] => IO.println s!"{inlinePrivateBad 1}"
  | _ => IO.println "end"
