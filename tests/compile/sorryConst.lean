/-!
Constants that depend on `sorry` must not be evaluated at program startup, only when they are used
(#1388).
-/

class NatCast' (R : Type) where
  natCast : Nat → R

instance : NatCast' Int where
  natCast := sorry

def badNat : Nat := sorry
def badUInt8 : UInt8 := sorry
def badUInt64 : UInt64 := sorry
def badFloat : Float := sorry
def badPair : Nat × Nat := (badNat, 1)
def badTransitively : Nat := badNat + 1

def badExcept : Except Nat Nat := sorry

-- The names generated for `badNat` must not clash with this one.
def badNat.once : Nat := 1

/--
error: Type mismatch
  "x"
has type
  String
but is expected to have type
  Nat
-/
#guard_msgs in
def badElab : Nat := "x"

/-- Not inlined, as the compiler would otherwise remove the `sorry` from `good`. -/
@[noinline] def isOne (n : Nat) : Bool := n == 1

/-- Depends on `sorry`, but has a value. -/
def good : Nat := if isOne 1 then 42 else badNat

def usesBad (n : Nat) : Nat :=
  if n == 0 then
    badNat + badUInt8.toNat + badUInt64.toNat + badFloat.toUInt64.toNat + badPair.1 + badTransitively
      + badExcept.toOption.getD 0 + badElab + (NatCast'.natCast (R := Int) n).toNat
  else
    good + badNat.once

def main (args : List String) : IO Unit := do
  IO.println s!"{usesBad (args.length + 1)}"
