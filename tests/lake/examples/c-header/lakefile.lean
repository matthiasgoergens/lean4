import Lake
open System Lake DSL

/-!
C code that includes the headers Lake generates for its package's modules (#5829).
`c/ffi.c` implements `Ffi.add` and `FfiIR.mul` against `<cheader/Ffi.h>` and `<cheader/FfiIR.h>`;
nothing here asks for the headers explicitly, `buildO` finds them through the includes.
-/

package cheader

lean_lib Ffi

/-- Not needed by `app`; its header is built only once `c/local.h` includes it. -/
lean_lib Other

/-- Compiled through `leanir` (postponed code generation), which writes its header too. -/
lean_lib FfiIR where
  leanOptions := #[⟨`compiler.postponeCompile, true⟩]

input_file ffi.c where
  path := "c" / "ffi.c"
  text := true

target ffi.o pkg : FilePath := do
  let srcJob ← ffi.c.fetch
  let oFile := pkg.buildDir / "c" / "ffi.o"
  let weakArgs := #["-I", (← getLeanIncludeDir).toString]
  buildO oFile srcJob weakArgs #["-fPIC"] "cc" getLeanTrace

@[default_target]
lean_exe app where
  root := `Main
  moreLinkObjs := #[ffi.o]
