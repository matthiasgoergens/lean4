module

@[extern "chdr_mul"]
public opaque mul (a b : UInt64) : UInt64

@[extern "chdr_private"]
opaque priv (a : UInt64) : UInt64

public def viaPriv (a : UInt64) : UInt64 := priv a
