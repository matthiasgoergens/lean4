/-!
`IO.waitAny` called from a pool task must not deadlock when every worker is busy (#16822).
The test runs with a single worker thread (see `.init.sh`), so `outer` occupies the only worker
and `inner` can only run if `IO.waitAny` makes room for another worker, as `IO.wait` does.
-/

def main : IO UInt32 := do
  let outer ← IO.asTask do
    let inner ← IO.asTask (pure (42 : Nat))
    let v ← IO.waitAny [inner]
    IO.println s!"inner={v}"
  -- Poll instead of waiting for `outer` so that a regression fails the test instead of hanging it.
  -- A passing run finishes at once, so the generous deadline only delays the report of a regression.
  for _ in [0:600] do
    if ← IO.hasFinished outer then
      IO.println "outer finished"
      return 0
    IO.sleep 100
  IO.println "outer still running after 60 s"
  -- Returning from `main` would wait for the blocked worker forever.
  IO.Process.exit 1
