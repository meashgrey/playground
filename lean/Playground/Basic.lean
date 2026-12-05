-- `theorem` used to define a mathematical theorem, `P : Prop` is a
-- variable `P` with type `Prop`, : `P → P` is the return type and
-- that's also the proposition we want to prove.
-- `:=` begins to provide proof, `fun h => h` is a constructed function
-- used to prove this proposition.
theorem identity (P : Prop) : P → P :=
  fun h => h

-- variable
def answer : Nat := 24

-- function
def double (n : Nat) : Nat :=
  n * 2

#eval double 21 -- 42, #eval is used to evaluate the expression

theorem one_add_one : 1 + 1 = 2 := by
  rfl

-- `by` means entering "tactic mode"
-- rfl tactic uses definitional equality

theorem identity' (P : Prop) : P → P := by
  intro h
  -- introduce the premise
  exact h
  -- use premise to prove the proposition
  -- in tactic mode, Lean4 will maintain a proof context including
  -- proof goal and local context

-- x : A
-- In type theory, it's called typing judgement
--  Γ ⊢ x : A, here Γ is current context

#check (42 : Nat)
#check (-3 : Int)
#check true     -- Bool.true, Bool
#check "hello"  -- String
#check Nat      -- Type
#check Int      -- Type
#check Type     -- Type 1
#check Type 1   -- Type 2 ...
-- It constructs the hierarchy of ["type-universe"]
--  Type_i : Type_(i + 1)
#check (1 + 1 = 2)      -- Prop
#check (1 + 1 == 2)     -- Bool
#check (True ∧ False)   -- Prop
#check one_add_one      -- 1 + 1 = 2
#check Prop             -- Type
#check (Sort 0 : Sort 1)
#check (Prop : Sort 1)  -- typing judgement

-- Prop
--    ↑
-- 1 + 1 = 2 (specific proposition)
--    ↑
-- one_add_one (detailed proof of 1 + 1 = 2)

-- Lean4 uses `Sort` to describe type universe and prop universe
-- Prop ≡ Sort 0 : Type ≡ Sort 1
-- Type ≡ Sort 1

#eval decide (1 = 1)      -- true
#eval decide (1 + 2 = 4)  -- false

-- decide needs Decidable instance
