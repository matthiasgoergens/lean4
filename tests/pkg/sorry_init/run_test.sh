# Constants that depend on `sorry` must not be evaluated when their module is initialized, only when
# they are used, including from other modules and from interpreted code (#1388).

rm -rf .lake

# Loads the shared library of `Bad` into `lean`
run lake build Main

run lake build use useModule usePrivate

# $1 is a command that runs `main` of one of the modules. The remaining arguments are the constants for
# which it must panic.
function check_uses {
  run_main="$1"; shift
  capture $run_main
  check_out_contains "42 [0, 1, 2] 8 64 0.500000 43 5"
  check_out_contains "end"
  for const in "$@"; do
    capture_fail $run_main "$const"
    check_out_contains "42 [0, 1, 2] 8 64 0.500000 43 5"
    check_out_contains "INTERNAL PANIC: executed 'sorry'"
  done
}

check_uses "./.lake/build/bin/use" bad moduleBad
check_uses "./.lake/build/bin/useModule" moduleBad inlinePrivateBad
check_uses "./.lake/build/bin/usePrivate" privateBad

# Interpreted code reads the constants from the shared libraries of `Bad` and `ModuleBad`
check_uses "lake lean Use.lean -- --run Use.lean" bad moduleBad
check_uses "lake lean UseModule.lean -- --run UseModule.lean" moduleBad inlinePrivateBad
check_uses "lake lean UsePrivate.lean -- --run UsePrivate.lean" privateBad
