import Bad
import ModuleBad

def main (args : List String) : IO Unit := do
  IO.println s!"{good} {goodList} {goodUInt8} {goodUInt64} {goodFloat} {exportedGood} {initialized}"
  (← IO.getStdout).flush
  match args with
  | ["bad"] => IO.println s!"{bad}"
  | ["moduleBad"] => IO.println s!"{moduleBad}"
  | _ => IO.println "end"
