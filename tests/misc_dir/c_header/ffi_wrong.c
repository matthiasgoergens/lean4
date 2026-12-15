// Definitions that disagree with Ffi.lean; each must be rejected by the C compiler.
#include "Ffi.h"

#if WRONG == 1
// The second parameter is a `UInt64` in Lean.
uint64_t ffi_add(uint64_t a, uint32_t b) {
  return a + b;
}
#elif WRONG == 2
// The world parameter is not passed any more; only `(void)` in the header catches this.
uint32_t ffi_count(lean_object * w) {
  return 0;
}
#endif
