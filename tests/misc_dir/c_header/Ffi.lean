/-!
Tests the C header that `lean --h` writes (#5829): it declares the module's `@[extern]` and
`@[export]` functions and its initializer, and C code that includes it is checked against the
signatures Lean uses.  See `run_test.sh`.
-/

@[extern "ffi_add"]
opaque add (a b : UInt64) : UInt64

/-- A borrowed object parameter and a scalar result of `Bool`. -/
@[extern "ffi_greet"]
opaque greet (name : @& String) (excited : Bool) : String

/-- The world parameter is dropped, so the C function has no parameters at all. -/
@[extern "ffi_count"]
opaque count : BaseIO UInt32

/-- The erased type parameter is dropped for a plain C `@[extern]`. -/
@[extern "ffi_size"]
opaque size {α : Type} (xs : @& Array α) : USize

/-- Implemented inline, so not part of the C interface. -/
@[extern c inline "#1 + 1"]
opaque succ (n : UInt8) : UInt8

@[export ffi_twice]
def twice (s : String) : String := s ++ s

/-- A nullary `@[export]` is a C variable. -/
@[export ffi_version]
def version : Nat := 3

@[export ffi_log]
def log (n : UInt64) : IO Unit := IO.println s!"log {n}"

/-- Neither `@[export]` nor `@[extern]`, so not part of the C interface. -/
def helper (n : Nat) : Nat := n + version

def main : IO Unit := do
  IO.println (add 2 3)
  IO.println (greet "Lean" true)
  IO.println (← count)
  IO.println (← count)
  IO.println (size #[1, 2, 3])
  IO.println (succ 41)
  IO.println (helper 1)
