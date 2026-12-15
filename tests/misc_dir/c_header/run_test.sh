# Tests the C header written by `lean --h` (#5829).
LEANC_SHARED_ARGS=(-leanshared -lleanshared)
if [[ "$OSTYPE" != "cygwin" && "$OSTYPE" != "msys" ]]; then
  LEANC_SHARED_ARGS+=(-Wl,-rpath,"$BUILD_DIR/lib/lean")
fi

rm -rf produced
mkdir produced

# The header declares exactly the module's C interface.
run lean -Dcompiler.postponeCompile=false --c=produced/Ffi.c --h=produced/Ffi.h Ffi.lean
run $DIFF -- Ffi.h.expected produced/Ffi.h
run lean -Dcompiler.postponeCompile=false --c=produced/Mod.c --h=produced/Mod.h Mod.lean
run $DIFF -- Mod.h.expected produced/Mod.h

# C code with the right signatures compiles against the header, links and runs.
run leanc ${LEANC_OPTS-} -Iproduced -o produced/ffi ffi.c produced/Ffi.c "${LEANC_SHARED_ARGS[@]}"
capture_only Ffi.lean ./produced/ffi
check_out_file
check_exit_is 0

# C code with a wrong signature does not compile.
for wrong in 1 2; do
  capture_fail leanc ${LEANC_OPTS-} -Iproduced -DWRONG=$wrong -c -o produced/ffi_wrong.o ffi_wrong.c
  check_out_contains "conflicting types for"
done

# An unchanged header is not rewritten, so tools that compare modification times do not rebuild
# the C code that includes it.  A changed one is.
touch -t 200001010000 produced/old produced/Ffi.h
run lean -Dcompiler.postponeCompile=false --c=produced/Ffi.c --h=produced/Ffi.h Ffi.lean
if [[ produced/Ffi.h -nt produced/old ]]; then fail "unchanged header was rewritten"; fi
echo "// stale" >> produced/Ffi.h
touch -t 200001010000 produced/Ffi.h
run lean -Dcompiler.postponeCompile=false --c=produced/Ffi.c --h=produced/Ffi.h Ffi.lean
[[ produced/Ffi.h -nt produced/old ]] || fail "changed header was not rewritten"
run $DIFF -- Ffi.h.expected produced/Ffi.h
