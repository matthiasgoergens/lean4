module

/-! Constants that depend on `sorry`, for importers of all kinds to agree on how to read them. -/

public def moduleBad : Nat := sorry

def privateBad : Nat := sorry

@[inline] public def inlinePrivateBad (n : Nat) : Nat := privateBad + n

/-- Not inlined, as the compiler would otherwise remove the `sorry`s below. -/
@[noinline] def isOne (n : Nat) : Bool := n == 1

-- These depend on `sorry`, but have a value.
public def good : Nat := if isOne 1 then 42 else sorry
public def goodList : List Nat := if isOne 1 then List.range 3 else sorry
public def goodUInt8 : UInt8 := if isOne 1 then 8 else sorry
public def goodUInt64 : UInt64 := if isOne 1 then 64 else sorry
public def goodFloat : Float := if isOne 1 then 0.5 else sorry

-- Initialized at startup, as foreign code may read it.
@[export exported_good]
public def exportedGood : Nat := if isOne 1 then 43 else sorry

def mkInitialized : IO Nat := pure 5

-- Set by `mkInitialized`, which importing modules cannot see. The separate `attribute` command makes
-- the compiler record that the body depends on `sorry`.
public opaque initialized : Nat := sorry
attribute [init mkInitialized] initialized
