#include <cheader/Ffi.h>
#include <cheader/FfiIR.h>
#include "local.h"

uint64_t chdr_add(uint64_t a, uint64_t b) {
  return a + b;
}

uint64_t chdr_mul(uint64_t a, uint64_t b) {
  return a * b;
}

uint64_t chdr_private(uint64_t a) {
  return a + 1;
}
