import Lake.Toml.Load
open Lean Lake.Toml

/-!
A one-digit integer is accepted as the last thing in the input, as it is anywhere else.
-/

def accepts (text : String) : IO Bool := do
  let log := match ← (loadToml (Parser.mkInputContext text "<input>")).toBaseIO with
    | .ok _ => none
    | .error log => some log
  return log.isNone

def expectAccepted (text : String) : IO Unit := do
  unless (← accepts text) do
    throw <| IO.userError s!"{repr text} should be accepted"

def expectRefused (text : String) : IO Unit := do
  if (← accepts text) then
    throw <| IO.userError s!"{repr text} should be refused"

#eval do
  for text in ["a = 1", "b = 9", "a = 1\r\nb = 2", "a = 0", "a = 12", "a = 123", "a = 1234", "a = 1\n",
      "a = 1 ", "a = [1]", "a = +1", "a = 1.5"] do
    expectAccepted text
  for text in ["a = 1_", "a = ", "a = 01", "a = 1x"] do
    expectRefused text
