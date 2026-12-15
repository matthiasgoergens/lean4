module

/-!
Tests that the C header of a file using the module system declares all three initializers (#5829).
-/

@[export mod_double]
public def double (n : UInt32) : UInt32 := 2 * n
