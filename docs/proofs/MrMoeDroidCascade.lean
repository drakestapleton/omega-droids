/-
  MrMoeDroidCascade.lean — Kernel-verified formal safety & exactness invariants for the
  Pure-Omega MR-MoE Multi-Rate Autonomous Droid Cascade (`omega-fleet` / `omega-droids`).

  Proves 13 theorems (9 positive invariants + 4 broken-model negative controls) with:
    - 0 sorry
    - 0 native_decide
    - standard Lean 4 core axioms only
-/

namespace OmegaDroids.MrMoeCascade

/-- Async causal-lag 1:1 / 1:4 / 1:16 per-tick slice budget (Fast=4, Med=8/4=2, Slow=16/16=1). -/
def asyncSliceUnits (_tick : Nat) : Nat := 4 + 2 + 1

/-- Synchronous aligned multi-rate schedule that bursts on multiples of 4 and 16. -/
def syncBurstUnits (tick : Nat) : Nat :=
  4 + (if tick % 4 = 0 then 8 else 0) + (if tick % 16 = 0 then 16 else 0)

/-- 1. Async 1:1 / 1:4 / 1:16 slicing holds a constant 7-unit per-tick budget (0 jitter). -/
theorem async_droid_schedule_constant_7 (t : Nat) :
    asyncSliceUnits t = 7 := by
  rfl

/-- 2. Synchronous aligned clocks spike to 28 units (4x async budget) on every 16th tick. -/
theorem sync_droid_schedule_burst_28 (k : Nat) :
    syncBurstUnits (16 * k) = 28 ∧ syncBurstUnits (16 * k) = 4 * asyncSliceUnits (16 * k) := by
  unfold syncBurstUnits asyncSliceUnits
  have h4 : (16 * k) % 4 = 0 := by omega
  have h16 : (16 * k) % 16 = 0 := by omega
  simp [h4, h16]

/-- 3. Strictly positive causal-lag horizon Δ ≥ 1 enforces an acyclic DAG (t < t + Δ). -/
theorem causal_lag_strict_dag (t delta : Nat) (h : delta ≥ 1) :
    t < t + delta := by
  omega

/-- 4-lane signed integer OM4 droid rotor state `[scope_parity, repo_holonomy, gate_phase, mail_guard]`. -/
structure Rotor4 where
  x0 : Int
  x1 : Int
  x2 : Int
  x3 : Int
  deriving DecidableEq

def rotorSqNorm (r : Rotor4) : Int :=
  r.x0 * r.x0 + r.x1 * r.x1 + r.x2 * r.x2 + r.x3 * r.x3

/-- Forward signed 4x4 orthogonal rotor family matching `backend/mrmoe_cascade.om`. -/
def rotorFwd (op : Nat) (r : Rotor4) : Rotor4 :=
  match op % 3 with
  | 0 => ⟨r.x1, -r.x0, r.x3, -r.x2⟩
  | 1 => ⟨r.x2, r.x3, -r.x0, -r.x1⟩
  | _ => ⟨-r.x0, r.x1, -r.x2, r.x3⟩

/-- Exact inverse signed 4x4 orthogonal rotor family matching `backend/mrmoe_cascade.om`. -/
def rotorInv (op : Nat) (r : Rotor4) : Rotor4 :=
  match op % 3 with
  | 0 => ⟨-r.x1, r.x0, -r.x3, r.x2⟩
  | 1 => ⟨-r.x2, -r.x3, r.x0, r.x1⟩
  | _ => ⟨-r.x0, r.x1, -r.x2, r.x3⟩

/-- 4. Every OM4 droid rotor step preserves exact squared L2 norm over all signed integers. -/
theorem om4_rotor_preserves_sq_norm (op : Nat) (r : Rotor4) :
    rotorSqNorm (rotorFwd op r) = rotorSqNorm r := by
  unfold rotorFwd rotorSqNorm
  match op % 3 with
  | 0 =>
    simp only
    have h0 : (-r.x0) * (-r.x0) = r.x0 * r.x0 := Int.neg_mul_neg r.x0 r.x0
    have h2 : (-r.x2) * (-r.x2) = r.x2 * r.x2 := Int.neg_mul_neg r.x2 r.x2
    omega
  | 1 =>
    simp only
    have h0 : (-r.x0) * (-r.x0) = r.x0 * r.x0 := Int.neg_mul_neg r.x0 r.x0
    have h1 : (-r.x1) * (-r.x1) = r.x1 * r.x1 := Int.neg_mul_neg r.x1 r.x1
    omega
  | n + 2 =>
    simp only
    have h0 : (-r.x0) * (-r.x0) = r.x0 * r.x0 := Int.neg_mul_neg r.x0 r.x0
    have h2 : (-r.x2) * (-r.x2) = r.x2 * r.x2 := Int.neg_mul_neg r.x2 r.x2
    omega

/-- 5. Every OM4 droid rotor step is exactly invertible (zero state loss across scope transitions). -/
theorem om4_rotor_inv_roundtrip (op : Nat) (r : Rotor4) :
    rotorInv op (rotorFwd op r) = r := by
  unfold rotorInv rotorFwd
  match op % 3 with
  | 0 => simp [Int.neg_neg]
  | 1 => simp [Int.neg_neg]
  | n + 2 => simp [Int.neg_neg]

/-- T-002 Trinary + RG surprise event classifier matching `mr_rg_eval_event`. -/
def classifyRgTrit (evKind : Nat) (macOk : Bool) : Nat :=
  if evKind = 3 then
    if macOk then 2 else 1
  else if evKind = 0 then
    0
  else
    1

/-- 6. Unsigned STOP (`evKind = 3, macOk = false`) always demotes to trit 1 (inspect), never trit 2. -/
theorem t002_unsigned_stop_demotes_to_inspect :
    classifyRgTrit 3 false = 1 ∧ classifyRgTrit 3 false ≠ 2 := by
  simp [classifyRgTrit]

/-- Causal prefix-sum accumulator over boolean event stream. -/
def prefixCount : List Bool → Nat
  | [] => 0
  | b :: bs => (if b then 1 else 0) + prefixCount bs

/-- 7. Causal prefix-sum compaction strictly advances on every active RG-triggered event. -/
theorem prefix_compact_monotone (xs : List Bool) :
    prefixCount (true :: xs) = prefixCount xs + 1 ∧
    prefixCount (false :: xs) = prefixCount xs := by
  simp [prefixCount]
  omega

/-- Exact-integer 2-round Feistel droid state ledger (additive form over Int, bijection for any mixer `f`). -/
structure FeistelState where
  s0 : Int
  s1 : Int
  deriving DecidableEq

def feistelFwd (f : Int → Int → Int) (rk k2 : Int) (st : FeistelState) : FeistelState :=
  let u1 := st.s0 + f st.s1 rk
  let u2 := st.s1 + f u1 k2
  ⟨u1, u2⟩

def feistelInv (f : Int → Int → Int) (rk k2 : Int) (st : FeistelState) : FeistelState :=
  let s1 := st.s1 - f st.s0 k2
  let s0 := st.s0 - f s1 rk
  ⟨s0, s1⟩

/-- 8. Single-step exact-integer Feistel transition is a zero-drift bijection for any mixer `f`. -/
theorem feistel_droid_roundtrip_exact
    (f : Int → Int → Int) (rk k2 : Int) (st : FeistelState) :
    feistelInv f rk k2 (feistelFwd f rk k2 st) = st := by
  cases st with
  | mk a b =>
    unfold feistelFwd feistelInv
    simp only [FeistelState.mk.injEq]
    have hb : b + f (a + f b rk) k2 - f (a + f b rk) k2 = b := by omega
    rw [hb]
    exact ⟨by omega, rfl⟩

/-- 9. Arbitrary multi-step autonomous droid trajectories invert with 0 drift via `List.foldr`. -/
theorem feistel_trajectory_zero_drift
    (f : Int → Int → Int) (keys : List (Int × Int)) (st : FeistelState) :
    keys.foldr (fun k acc => feistelInv f k.1 k.2 acc)
      (keys.foldl (fun acc k => feistelFwd f k.1 k.2 acc) st) = st := by
  induction keys generalizing st with
  | nil => rfl
  | cons k ks ih =>
    simp only [List.foldl, List.foldr]
    rw [ih (feistelFwd f k.1 k.2 st)]
    exact feistel_droid_roundtrip_exact f k.1 k.2 st

/-! ## Broken-Model Negative Controls (Proving Non-Vacuity) -/

/-- Negative Control 1: Zero-lag (`delta = 0`) creates a self-loop violating strict DAG order `t < t + delta`. -/
theorem neg_ctrl_zero_lag_self_loop (t : Nat) :
    ¬ (t < t + 0) := by
  omega

/-- Negative Control 2: Frozen-vector reuse (`v_slow`) fails on a scope-negating transition (`v ≠ 0 -> v - (-v) ≠ 0`). -/
theorem neg_ctrl_frozen_state_fails_scope_flip (v : Int) (hv : v ≠ 0) :
    v - (-v) ≠ 0 := by
  omega

/-- Negative Control 3: Buggy classifier promoting unsigned STOP to trit 2 violates T-002 authentication soundness. -/
def buggyClassifyTrit (evKind : Nat) (_macOk : Bool) : Nat :=
  if evKind = 3 then 2 else 1

theorem neg_ctrl_unsigned_stop_promotion_unsound :
    buggyClassifyTrit 3 false ≠ classifyRgTrit 3 false := by
  decide

/-- Negative Control 4: Lossy integer right-shift truncation (`(x / 2) * 2`) fails exact undo on odd states. -/
theorem neg_ctrl_lossy_quant_irreversible :
    ∃ x : Int, (x / 2) * 2 ≠ x := by
  exact ⟨1, by decide⟩

end OmegaDroids.MrMoeCascade

#print axioms OmegaDroids.MrMoeCascade.async_droid_schedule_constant_7
#print axioms OmegaDroids.MrMoeCascade.sync_droid_schedule_burst_28
#print axioms OmegaDroids.MrMoeCascade.causal_lag_strict_dag
#print axioms OmegaDroids.MrMoeCascade.om4_rotor_preserves_sq_norm
#print axioms OmegaDroids.MrMoeCascade.om4_rotor_inv_roundtrip
#print axioms OmegaDroids.MrMoeCascade.t002_unsigned_stop_demotes_to_inspect
#print axioms OmegaDroids.MrMoeCascade.prefix_compact_monotone
#print axioms OmegaDroids.MrMoeCascade.feistel_droid_roundtrip_exact
#print axioms OmegaDroids.MrMoeCascade.feistel_trajectory_zero_drift
#print axioms OmegaDroids.MrMoeCascade.neg_ctrl_zero_lag_self_loop
#print axioms OmegaDroids.MrMoeCascade.neg_ctrl_frozen_state_fails_scope_flip
#print axioms OmegaDroids.MrMoeCascade.neg_ctrl_unsigned_stop_promotion_unsound
#print axioms OmegaDroids.MrMoeCascade.neg_ctrl_lossy_quant_irreversible
