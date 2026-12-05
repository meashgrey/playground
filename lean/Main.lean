import Playground.Basic

/-!
# Playground

Run with `lake exe playground` (or `lake build` then
`.lake/build/bin/playground`).
-/

def main : IO Unit := do
  IO.println hello
  IO.println s!"2 + 2 = {2 + 2}"
