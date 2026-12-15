// Implements the `@[extern]` declarations of Ffi.lean against the generated header.
#include "Ffi.h"

uint64_t ffi_add(uint64_t a, uint64_t b) {
  return a + b;
}

lean_obj_res ffi_greet(b_lean_obj_arg name, uint8_t excited) {
  lean_inc(name);
  lean_object * res = ffi_twice(name);
  if (excited) {
    lean_object * bang = lean_mk_string("!");
    res = lean_string_append(res, bang);
    lean_dec(bang);
  }
  return res;
}

uint32_t ffi_count(void) {
  static uint32_t n = 0;
  lean_dec(ffi_log(n));
  return ++n;
}

size_t ffi_size(b_lean_obj_arg xs) {
  return lean_array_size(xs);
}
