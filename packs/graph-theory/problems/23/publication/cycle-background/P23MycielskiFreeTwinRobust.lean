import P23MycielskiFreeTwinMass
import P23CutL1

/-! A strict all-twin-mass certificate extends to an explicit L1
neighborhood of normalized original/apex weights. Profile minima may
change branches inside the neighborhood; the estimates include ties. -/

set_option autoImplicit false

namespace Erdos.P23.MycielskiFreeTwinRobust

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiTwinLP
open Erdos.P23.MycielskiFreeTwinMass Erdos.P23.CutL1
noncomputable section
open scoped Classical

variable {J V : Type} [Fintype J] [Fintype V]

theorem profile_difference_le (G : SimpleGraph V) (a a0 : V → ℝ)
    (c : V → Bool) (v : V) (q : Bool) :
    profile G a c v q ≤ profile G a0 c v q + l1 (fun u ↦ a u - a0 u) := by
  rw [profile, profile, l1, ← sum_add_distrib]
  apply sum_le_sum
  intro u _
  split_ifs
  · linarith [le_abs_self (a u - a0 u)]
  · simpa only [zero_add] using abs_nonneg (a u - a0 u)

theorem twin_profile_difference_le (G : SimpleGraph V) (a a0 : V → ℝ)
    (z z0 : ℝ) (c : V → Bool) (v : V) :
    min (z + profile G a c v false) (profile G a c v true) ≤
      min (z0 + profile G a0 c v false) (profile G a0 c v true) +
        (l1 (fun u ↦ a u - a0 u) + |z - z0|) := by
  have hf := profile_difference_le G a a0 c v false
  have ht := profile_difference_le G a a0 c v true
  have hz := le_abs_self (z - z0)
  rw [← min_add_add_right]
  exact min_le_min (by linarith) (by linarith [abs_nonneg (z - z0)])

theorem parent_cost_difference_le (G : SimpleGraph V) (a a0 : V → ℝ)
    (ha : ∀ v, 0 ≤ a v) (ha0 : ∀ v, 0 ≤ a0 v)
    (hA : mass a ≤ 1) (hA0 : mass a0 ≤ 1) (c : V → Bool) :
    cost G a c ≤ cost G a0 c + l1 (fun v ↦ a v - a0 v) := by
  have h := cost_difference G c a a0
  rw [l1_of_nonneg a ha, l1_of_nonneg a0 ha0] at h
  have hp := mul_le_mul_of_nonneg_right (show mass a + mass a0 ≤ 2 by linarith)
    (l1_nonneg (fun v ↦ a v - a0 v))
  linarith

theorem mean_perturbation_le (p p0 : J → ℝ) (mix : J → ℝ) (ε : ℝ)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hp : ∀ j, p j ≤ p0 j + ε) :
    (∑ j, mix j * p j) ≤ (∑ j, mix j * p0 j) + ε := by
  calc
    _ ≤ ∑ j, mix j * (p0 j + ε) :=
      sum_le_sum (fun j _ ↦ mul_le_mul_of_nonneg_left (hp j) (hmix j))
    _ = _ := by simp only [mul_add, sum_add_distrib, ← sum_mul, hsum, one_mul]

theorem unit_robust_budget (P κ ε : ℝ) :
    dualExcess (P + ε) (κ + ε) 1 =
      dualExcess P κ 1 + (25 * κ / 2) * ε + 25 * ε ^ 2 / 4 := by
  unfold dualExcess
  ring

/-- Whole normalized outer neighborhoods, with arbitrary nonnegative
twin mass. Only the certificate at the center and its explicit radius
budget are hypotheses; no common active profile branch is required. -/
theorem completedCost_neighborhood [Nonempty J]
    (G : SimpleGraph V) (a a0 b : V → ℝ) (z z0 : ℝ) (cuts : J → V → Bool)
    (mix : J → ℝ) (κ ε : ℝ)
    (ha : ∀ v, 0 ≤ a v) (ha0 : ∀ v, 0 ≤ a0 v)
    (hz : 0 ≤ z) (hz0 : 0 ≤ z0)
    (hT : mass a + z = 1) (hT0 : mass a0 + z0 = 1)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j *
      min (z0 + profile G a0 (cuts j) v false) (profile G a0 (cuts j) v true)) ≤ κ)
    (hradius : l1 (fun v ↦ a v - a0 v) + |z - z0| ≤ ε)
    (hbudget : dualExcess (∑ j, mix j * cost G a0 (cuts j)) κ 1 +
      (25 * κ / 2) * ε + 25 * ε ^ 2 / 4 ≤ 0)
    (hb : ∀ v, 0 ≤ b v) :
    ∃ j, 25 * completedCost G a b z (cuts j) ≤ (mass a + (∑ v, b v) + z) ^ 2 := by
  have hp (j : J) : cost G a (cuts j) ≤ cost G a0 (cuts j) + ε := by
    have h := parent_cost_difference_le G a a0 ha ha0 (by linarith) (by linarith) (cuts j)
    linarith [abs_nonneg (z - z0)]
  have hmean := mean_perturbation_le (fun j ↦ cost G a (cuts j))
    (fun j ↦ cost G a0 (cuts j)) mix ε hmix hsum hp
  have hcol' (v : V) : (∑ j, mix j *
      min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true)) ≤ κ + ε := by
    have hp' (j : J) :
        min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true) ≤
        min (z0 + profile G a0 (cuts j) v false) (profile G a0 (cuts j) v true) + ε := by
      have h := twin_profile_difference_le G a a0 z z0 (cuts j) v
      linarith
    exact (mean_perturbation_le _ _ mix ε hmix hsum hp').trans (add_le_add (hcol v) le_rfl)
  have hgap : dualExcess (∑ j, mix j * cost G a (cuts j)) (κ + ε) 1 ≤ 0 := by
    rw [← unit_robust_budget] at hbudget
    unfold dualExcess at hbudget ⊢
    linarith
  obtain ⟨j, hj⟩ := completedCost_sharp_bound G a b z 1 cuts mix (κ + ε)
    hmix hsum hcol' hgap hb
  refine ⟨j, ?_⟩
  convert hj using 1
  congr 1
  linarith

end
end Erdos.P23.MycielskiFreeTwinRobust
