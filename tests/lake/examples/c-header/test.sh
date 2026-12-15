#!/usr/bin/env bash
set -euxo pipefail

# Tests the C headers Lake generates for a package's modules (#5829).

source ../../tests/common.sh

./clean.sh
copy_to_work lakefile.lean Ffi.lean FfiIR.lean Other.lean Main.lean c

FFI_H=.lake/build/include/cheader/Ffi.h
FFI_IR_H=.lake/build/include/cheader/FfiIR.h

# Building only the object file builds the headers it includes first.
$LAKE build ffi.o
grep -F 'uint64_t chdr_add(uint64_t, uint64_t);' $FFI_H
grep -F 'lean_obj_res chdr_greeting(uint64_t);' $FFI_H
# `leanir` writes the header of a module whose code generation is postponed,
# including its private `@[extern]` declarations.
grep -F 'uint64_t chdr_mul(uint64_t, uint64_t);' $FFI_IR_H
grep -F 'uint64_t chdr_private(uint64_t);' $FFI_IR_H
# The trace of the first build already covers what the generated headers include.
$LAKE build ffi.o --no-build

# Builds outside Lake can ask for the paths.
test "$($LAKE query +Ffi:h)" -ef $FFI_H
$LAKE query Ffi:headers | grep -F 'cheader/Ffi.h'

$LAKE build
test "$(.lake/build/bin/app)" = "$(printf '5\n6\n8')"
$LAKE build --no-build

# A change that leaves the module's C interface alone does not touch the header,
# so the C file is not rebuilt.
touch -r $FFI_H before
echo 'def unrelated : Nat := 1' >> Ffi.lean
$LAKE build -v > build.out 2>&1
grep -F 'Built Ffi' build.out
if grep -F 'ffi.o' build.out | grep -F 'Built'; then
  echo "ffi.o was rebuilt although Ffi.h did not change"; exit 1
fi
if [ $FFI_H -nt before ]; then
  echo "Ffi.h was rewritten although it did not change"; exit 1
fi

# A changed signature rebuilds the C file, and the C compiler rejects the old definition.
sed_i 's/(a b : UInt64) : UInt64/(a b : UInt32) : UInt32/' Ffi.lean
if $LAKE build > build.out 2>&1; then
  echo "build succeeded although chdr_add no longer matches Ffi.add"; exit 1
fi
grep -F 'conflicting types for' build.out
sed_i 's/uint64_t chdr_add(uint64_t a, uint64_t b)/uint32_t chdr_add(uint32_t a, uint32_t b)/' c/ffi.c
$LAKE build
test "$(.lake/build/bin/app)" = "$(printf '5\n6\n8')"

# A header that starts including a generated header gets that one built first.
test ! -e .lake/build/include/cheader/Other.h
echo '#include <cheader/Other.h>' >> c/local.h
$LAKE build
grep -F 'uint64_t chdr_other(uint64_t);' .lake/build/include/cheader/Other.h
