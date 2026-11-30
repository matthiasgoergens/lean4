import Lake.Toml.Load
open Lean Lake.Toml

/-!
The fraction of a second of a TOML time is stored with the number of digits it was written with, so
`fracMantissa / 10 ^ fracExponent` is the fraction, and a time prints back as it should.
-/

def timeOf (spelling : String) : IO Time := do
  match ← (loadToml (Parser.mkInputContext s!"a = {spelling}\n" "<input>")).toBaseIO with
  | .ok table =>
    match table.find? `a with
    | some (Value.dateTime _ (.localTime t)) => return t
    | _ => throw <| IO.userError s!"{spelling}: not read as a local time"
  | .error _ => throw <| IO.userError s!"{spelling}: refused"

def expectTime (spelling : String) (exponent mantissa : Nat) (printed : String) : IO Unit := do
  let t ← timeOf spelling
  unless t.fracExponent == exponent && t.fracMantissa == mantissa do
    throw <| IO.userError
      s!"{spelling}: stored exponent {t.fracExponent}, mantissa {t.fracMantissa}; expected {exponent}, {mantissa}"
  unless toString t == printed do
    throw <| IO.userError s!"{spelling}: printed {t}, expected {printed}"

/-- Whether two times are the same instant, so `.5` and `.50` are the same fraction. -/
def sameTime (a b : Time) : Bool :=
  a.hour == b.hour && a.minute == b.minute && a.second == b.second &&
    a.fracMantissa * 10 ^ b.fracExponent == b.fracMantissa * 10 ^ a.fracExponent

#eval do
  expectTime "00:00:00" 0 0 "00:00:00"
  expectTime "00:00:00.0" 1 0 "00:00:00"
  expectTime "00:00:00.5" 1 5 "00:00:00.500"
  expectTime "00:00:00.50" 2 50 "00:00:00.500"
  expectTime "00:00:00.05" 2 5 "00:00:00.050"
  expectTime "00:00:00.005" 3 5 "00:00:00.005"
  expectTime "00:00:00.123456" 6 123456 "00:00:00.123456"
  expectTime "00:00:00.000123" 6 123 "00:00:00.000123"
  -- What is printed reads back as the same time, though possibly with more digits
  for s in ["00:00:00.05", "00:00:00.5", "00:00:00.005", "00:00:00.123456"] do
    let t ← timeOf s
    unless sameTime (← timeOf (toString t)) t do
      throw <| IO.userError s!"{s}: printed and read back is a different time"
