/--
error: Type mismatch
  "x"
has type
  String
but is expected to have type
  Nat
-/
#guard_msgs in
def bad : Nat := "x"

def badUInt8 : UInt8 := sorry
