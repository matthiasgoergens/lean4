@[extern "chdr_add"]
opaque add (a b : UInt64) : UInt64

@[export chdr_greeting]
def greeting (n : UInt64) : String := s!"hello {n}"
