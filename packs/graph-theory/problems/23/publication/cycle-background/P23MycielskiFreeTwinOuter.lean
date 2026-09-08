import P23MycielskiFreeTwinMass
import P23MycielskiResidual
import P23SplitMenu

/-! Normalizing only original and apex mass leaves all twin vectors free.
The all-weight menu assertion is equivalent to this outer normalization.
The existence of suitable dual certificates everywhere is an explicit
remaining hypothesis, not an unconditional Step 4 result. -/

set_option autoImplicit false

namespace Erdos.P23.MycielskiFreeTwinOuter

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiBoundary Erdos.P23.MycielskiNormalForm
open Erdos.P23.MycielskiResidual Erdos.P23.MycielskiFreeTwinMass
open Erdos.P23.SplitMenu
noncomputable section
open scoped Classical

def outerCertificate (a : Fin 16 → ℝ) (z : ℝ) : Prop :=
  ∃ (mix : Fin 43 → ℝ) (κ : ℝ),
    (∀ j, 0 ≤ mix j) ∧ (∑ j, mix j = 1) ∧
    (∀ v, (∑ j, mix j * min (z + profile clebsch a (menuCut j) v false)
      (profile clebsch a (menuCut j) v true)) ≤ κ) ∧
    dualExcess (∑ j, mix j * cost clebsch a (menuCut j)) κ (mass a + z) ≤ 0

theorem menu_bound_of_outer_certificate (a b : Fin 16 → ℝ) (z : ℝ)
    (hcert : outerCertificate a z) (hb : ∀ v, 0 ≤ b v) : MenuBound a b z := by
  obtain ⟨mix, κ, hm, hs, hc, hg⟩ := hcert
  obtain ⟨j, hj⟩ := completedCost_sharp_bound clebsch a b z (mass a + z)
    menuCut mix κ hm hs hc hg hb
  refine ⟨menuCut j, menu_member j, ?_⟩
  convert hj using 1
  congr 1
  simp only [mass]
  ring

def UnitOuterMenuBound : Prop :=
  ∀ (a b : Fin 16 → ℝ) (z : ℝ),
    (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z →
    mass a + z = 1 → MenuBound a b z

theorem unit_outer_suffices (h : UnitOuterMenuBound)
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) : MenuBound a b z := by
  let T := mass a + z
  have hA : 0 ≤ mass a := sum_nonneg (fun v _ ↦ ha v)
  by_cases hT : 0 < T
  · let r := T⁻¹
    have hr : 0 < r := inv_pos.mpr hT
    apply (menuBound_scale_iff a b z r hr).mp
    apply h _ _ _ (fun v ↦ mul_nonneg hr.le (ha v))
      (fun v ↦ mul_nonneg hr.le (hb v)) (mul_nonneg hr.le hz)
    rw [mass_scale, ← mul_add]
    exact inv_mul_cancel₀ hT.ne'
  · have hz0 : z = 0 := by dsimp [T] at hT; linarith
    exact clebsch_boundary_menu a b z ha hb hz (Or.inl hz0)

/-- Exact reduction of the full assertion, including the zero-outer face.
Twin mass is unrestricted on the normalized side of the equivalence. -/
theorem all_weight_iff_unit_outer : AllWeightMenuBound ↔ UnitOuterMenuBound := by
  constructor
  · intro h a b z ha hb hz _
    exact h a b z ha hb hz
  · intro h a b z ha hb hz
    exact unit_outer_suffices h a b z ha hb hz

def UnitOuterDualCoverage : Prop :=
  ∀ (a : Fin 16 → ℝ) (z : ℝ), (∀ v, 0 ≤ a v) → 0 ≤ z →
    mass a + z = 1 → outerCertificate a z

/-- Conditional global consequence. Proving UnitOuterDualCoverage is the
remaining coverage task for this sufficient certificate route. -/
theorem all_weight_of_unit_outer_duals (h : UnitOuterDualCoverage) : AllWeightMenuBound := by
  apply all_weight_iff_unit_outer.mpr
  intro a b z ha hb hz hT
  exact menu_bound_of_outer_certificate a b z (h a z ha hz hT) hb

theorem graph_bound_of_unit_outer_duals (h : UnitOuterDualCoverage)
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) :
    ∃ d, 25 * cost (myc clebsch) (weights a b z) d ≤ (mass a + mass b + z) ^ 2 := by
  obtain ⟨c, _, hc⟩ := all_weight_of_unit_outer_duals h a b z ha hb hz
  exact ⟨coloring c (optimalTwins clebsch a z c) false, by rw [cost_optimalTwins]; exact hc⟩

end
end Erdos.P23.MycielskiFreeTwinOuter
