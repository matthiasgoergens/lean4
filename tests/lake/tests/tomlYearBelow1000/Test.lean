import Lake.Toml.Load
open Lean Lake.Toml

/-!
A date or date-time whose year starts with `0` is accepted (RFC 3339 allows any four digits), while
other numbers with a leading zero are still refused.
-/

def read (text : String) : IO (Option Table) := do
  match ← (loadToml (Parser.mkInputContext text "<input>")).toBaseIO with
  | .ok table => return some table
  | .error _ => return none

def expectDate (spelling expected : String) : IO Unit := do
  match ← read s!"a = {spelling}\n" with
  | some table =>
    match table.find? `a with
    | some (Value.dateTime _ d) =>
      unless toString d == expected do
        throw <| IO.userError s!"{spelling} was read as {d}, expected {expected}"
    | _ => throw <| IO.userError s!"{spelling} was not read as a date-time"
  | none => throw <| IO.userError s!"{spelling} should be accepted"

def expectRefused (text : String) : IO Unit := do
  if (← read text).isSome then
    throw <| IO.userError s!"{repr text} should be refused"

#eval do
  expectDate "0000-01-01" "0000-01-01"
  expectDate "0001-01-01" "0001-01-01"
  expectDate "0999-12-31" "0999-12-31"
  expectDate "0123-04-05" "0123-04-05"
  expectDate "0999-12-31T00:00:00Z" "0999-12-31T00:00:00Z"
  expectDate "0001-01-01 05:30:00" "0001-01-01T05:30:00"
  -- Still as before
  expectDate "1000-01-01" "1000-01-01"
  expectDate "05:30:00" "05:30:00"
  expectDate "00:00:00" "00:00:00"
  for text in ["a = 0001-13-01\n", "a = 0001-02-30\n", "a = 0001-01-1\n", "a = 0001\n", "a = 0001-\n",
      "a = 00\n", "a = 0123\n", "a = 01\n", "a = 01.5\n", "a = 00x\n", "a = 0999", "a = 00:61:00\n"] do
    expectRefused text
