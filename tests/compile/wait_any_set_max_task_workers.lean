/-!
Changing the worker maximum while a pool task is blocked in `IO.waitAny` must not leave the pool
unable to run later tasks: the extra worker that the waiting task allows for must not be taken out of
the new maximum when it resumes (#16822).
-/

def main : IO UInt32 := do
  IO.setMaxTaskWorkers 1
  let p : IO.Promise Nat ← IO.Promise.new
  let started : IO.Promise Unit ← IO.Promise.new
  let waiter ← IO.asTask do
    started.resolve ()
    IO.waitAny [p.result!]
  discard <| IO.wait started.result!
  -- Makes it likely that `waiter` is blocked in `IO.waitAny` when the maximum is set; the test
  -- passes either way.
  IO.sleep 100
  IO.setMaxTaskWorkers 1
  p.resolve 7
  discard <| IO.wait waiter
  let later ← IO.asTask (pure (5 : Nat))
  -- Poll instead of waiting for `later` so that a regression fails the test instead of hanging it.
  -- A passing run finishes at once, so the generous deadline only delays the report of a regression.
  for _ in [0:600] do
    if ← IO.hasFinished later then
      IO.println s!"later={← IO.wait later}"
      return 0
    IO.sleep 100
  IO.println "later still not finished after 60 s"
  -- Returning from `main` would wait for the stuck workers forever.
  IO.Process.exit 1
