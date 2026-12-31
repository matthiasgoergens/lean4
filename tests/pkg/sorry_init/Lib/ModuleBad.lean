module

public def moduleBad : Nat := sorry

def privateBad : Nat := sorry

public def getPrivateBad (n : Nat) : Nat := privateBad + n
