/-! Using a constant that depends on `sorry` panics when the constant is reached, not earlier. -/

def bad : Nat := sorry

def main (args : List String) : IO Unit := do
  IO.println "start"
  (← IO.getStdout).flush
  IO.println s!"{bad + args.length}"
