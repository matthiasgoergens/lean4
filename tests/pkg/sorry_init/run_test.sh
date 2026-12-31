# Constants that depend on `sorry` must not be evaluated when their module is initialized, only when
# they are used, including from other modules (#1388).

rm -rf .lake
lake build

# Loading a library with such constants into `lean`
capture lake lean Pair.lean
check_out_contains "2"

# The interpreter cannot use their native symbols
capture_fail lake lean Run.lean -- --run Run.lean
check_out_contains "start"
check_out_contains "uses 'sorry' and/or contains errors"

capture ./.lake/build/bin/unused
check_out_contains "hello"

function check_uses {
  exe="$1"; shift
  capture "./.lake/build/bin/$exe"
  check_out_contains "end"
  for const in "$@"; do
    capture_fail "./.lake/build/bin/$exe" "$const"
    check_out_contains "start"
    check_out_contains "INTERNAL PANIC: executed 'sorry'"
  done
}

check_uses used bad badUInt8 derived
check_uses usedModule moduleBad privateBad getPrivateBad
