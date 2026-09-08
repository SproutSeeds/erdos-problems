import P23MycielskiMoment
import P23MycielskiSpread

/-! Equivalence of the full 43-menu claim with one explicit normalized residual domain. -/

set_option autoImplicit false

namespace Erdos.P23.MycielskiResidual

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
open Erdos.P23.MycielskiNormalForm
noncomputable section
open scoped Classical

open Erdos.P23.MycielskiMoment

/-- The remaining domain after the proved symmetry, mass, spread, and moment reductions.
The last two inequalities use ordered edge weight, which counts every edge twice. -/
def ResidualDomain (a b : Fin 16 → ℝ) (z : ℝ) : Prop :=
  mass a + mass b + z = 1 ∧ NormalOriginal a ∧
  0 < z ∧ (2 : ℝ) / 5 < mass a ∧ (4 - 2 * z) / 25 < mass b ∧ z < 11 / 23 ∧
  40 * mass a < 633 * a 0 ∧ (16 : ℝ) / 633 < a 0 ∧
  5 * orderedEdges (myc clebsch) (weights a b z) < 2 ∧
  2 < 25 * (orderedEdges (myc clebsch) (weights a b z) - 2 * degreeMoment (weights a b z))

theorem failure_in_residual (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hmass : mass a + mass b + z = 1) (hn : NormalOriginal a)
    (hfail : ¬ MenuBound a b z) : ResidualDomain a b z := by
  have hf : ∀ c, AdaptiveMenu c → (1 : ℝ) / 25 < completedCost clebsch a b z c := by
    intro c hc
    by_contra h
    have hle := le_of_not_gt h
    apply hfail
    refine ⟨c, hc, ?_⟩
    rw [hmass]
    nlinarith
  obtain ⟨hzpos, hA, hB⟩ := clebsch_failure_region a b z ha hb hz hmass hf
  have hspread : 40 * mass a < 633 * a 0 := by
    by_contra h
    exact hfail (Erdos.P23.MycielskiSpread.clebsch_nearly_uniform_originals a b z (a 0)
      ha hb hz (ha 0) hn.1 (le_of_not_gt h))
  have hS : 0 < mass a + mass b + z := by rw [hmass]; norm_num
  have hdense : 5 * orderedEdges (myc clebsch) (weights a b z) < 2 := by
    by_contra h
    apply hfail
    apply dense_menu_bound a b z ha hb hz hS
    rw [hmass]
    nlinarith
  have hmoment : 2 < 25 * (orderedEdges (myc clebsch) (weights a b z) -
      2 * degreeMoment (weights a b z)) := by
    by_contra h
    apply hfail
    apply moment_menu_bound a b z ha hb hz hS
    rw [hmass]
    nlinarith
  exact ⟨hmass, hn, hzpos, hA, hB, by linarith, hspread, by linarith, hdense, hmoment⟩

def AllWeightMenuBound : Prop :=
  ∀ a b z, (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z → MenuBound a b z

/-- An exact reduction of the full Step 4 claim. The residual-domain assertion remains open. -/
theorem all_weight_iff_residual : AllWeightMenuBound ↔
    ∀ a b z, (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z →
      ResidualDomain a b z → MenuBound a b z := by
  constructor
  · intro h a b z ha hb hz _
    exact h a b z ha hb hz
  · intro h a b z ha hb hz
    apply unit_normal_original_suffices _ a b z ha hb hz
    intro a b z ha hb hz hmass hn
    by_contra hf
    exact hf (h a b z ha hb hz (failure_in_residual a b z ha hb hz hmass hn hf))

theorem graph_bound_of_residual
    (h : ∀ a b z, (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z →
      ResidualDomain a b z → MenuBound a b z)
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) :
    ∃ d, 25 * cost (myc clebsch) (weights a b z) d ≤ (mass a + mass b + z) ^ 2 := by
  obtain ⟨c, _, hc⟩ := all_weight_iff_residual.mpr h a b z ha hb hz
  refine ⟨coloring c (optimalTwins clebsch a z c) false, ?_⟩
  rwa [cost_optimalTwins]

end
end Erdos.P23.MycielskiResidual
