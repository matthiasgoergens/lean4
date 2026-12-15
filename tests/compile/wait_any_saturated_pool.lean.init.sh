# A single worker thread, both for the compiled binary and for the interpreter.
export LEAN_NUM_THREADS=1
TEST_LEANI_ARGS+=(-j1)
