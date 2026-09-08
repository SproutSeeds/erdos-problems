import P23MycielskiFreeTwinRobust
import P23MycielskiFreeTwinOuter

/-! An explicit original/apex L1 neighborhood with arbitrary twin weights.
Its center is the previously verified fixture outside the sufficient
residual-region ledger. The certificate uses all ten parity orientations. -/

set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000

namespace Erdos.P23.MycielskiFreeTwinExample

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiCut Erdos.P23.MycielskiTemplate
open Erdos.P23.MycielskiBoundary Erdos.P23.MycielskiNormalForm
open Erdos.P23.SplitMenu Erdos.P23.CutL1
open Erdos.P23.MycielskiFreeTwinMass Erdos.P23.MycielskiFreeTwinRobust
noncomputable section
open scoped Classical

def centerNat (v : Fin 16) : ℕ := if v = 0 then 2 else 1
def center (v : Fin 16) : ℝ := (centerNat v : ℝ) / 18
def parityIndex (j : Fin 10) : Fin 43 := j.castLE (by decide)
def cuts (j : Fin 10) : Fin 16 → Bool := menuCut (parityIndex j)

def parentNat (j : Fin 10) : ℕ := ∑ u : Fin 16, ∑ v : Fin 16,
  if clebsch.Adj u v ∧ cuts j u = cuts j v then centerNat u * centerNat v else 0
def profileNat (j : Fin 10) (v : Fin 16) (q : Bool) : ℕ :=
  ∑ u : Fin 16, if clebsch.Adj v u ∧ cuts j u = q then centerNat u else 0

theorem parent_counts : ∀ j, parentNat j = 18 := by decide
theorem column_counts : ∀ v, (∑ j : Fin 10,
    min (1 + profileNat j v false) (profileNat j v true)) ≤ 17 := by decide

theorem center_nonneg (v : Fin 16) : 0 ≤ center v := by unfold center; positivity
theorem center_mass : mass center + (1 : ℝ) / 18 = 1 := by
  norm_num [mass, center, centerNat, Fin.sum_univ_succ]

theorem center_cost (j : Fin 10) : cost clebsch center (cuts j) = (1 : ℝ) / 36 := by
  have ht (u v : Fin 16) : monoTerm clebsch center (cuts j) u v =
      (if clebsch.Adj u v ∧ cuts j u = cuts j v then
        (centerNat u : ℝ) * (centerNat v : ℝ) else 0) / 324 := by
    by_cases he : clebsch.Adj u v <;> by_cases hc : cuts j u = cuts j v
    all_goals simp [monoTerm, edgeTerm, he, hc, center]
    ring
  have hn : (∑ u : Fin 16, ∑ v : Fin 16,
      if clebsch.Adj u v ∧ cuts j u = cuts j v then
        (centerNat u : ℝ) * (centerNat v : ℝ) else 0) = 18 := by
    exact_mod_cast parent_counts j
  simp only [cost, orderedMono, ht, ← sum_div, hn]
  norm_num

theorem center_profile (j : Fin 10) (v : Fin 16) (q : Bool) :
    profile clebsch center (cuts j) v q = (profileNat j v q : ℝ) / 18 := by
  simp only [profile, profileNat, Nat.cast_sum, Nat.cast_ite, Nat.cast_zero, sum_div]
  apply sum_congr rfl
  intro u _
  split_ifs <;> simp [center]

theorem center_columns (v : Fin 16) :
    (∑ j : Fin 10, (1 : ℝ) / 10 *
      min ((1 : ℝ) / 18 + profile clebsch center (cuts j) v false)
        (profile clebsch center (cuts j) v true)) ≤ (17 : ℝ) / 180 := by
  have hn : (∑ j : Fin 10,
      min (1 + (profileNat j v false : ℝ)) (profileNat j v true : ℝ)) ≤ 17 := by
    exact_mod_cast column_counts v
  have ht (j : Fin 10) : (1 : ℝ) / 10 *
      min ((1 : ℝ) / 18 + profile clebsch center (cuts j) v false)
        (profile clebsch center (cuts j) v true) =
        min (1 + (profileNat j v false : ℝ)) (profileNat j v true : ℝ) / 180 := by
    rw [center_profile, center_profile, ← add_div]
    rw [min_div_div_right (by norm_num : (0 : ℝ) ≤ 18)]
    ring
  simp only [ht, ← sum_div]
  linarith

theorem center_parent_mean :
    (∑ j : Fin 10, (1 : ℝ) / 10 * cost clebsch center (cuts j)) = (1 : ℝ) / 36 := by
  simp only [center_cost]
  norm_num

theorem center_gap : dualExcess (∑ j : Fin 10, (1 : ℝ) / 10 *
    cost clebsch center (cuts j)) ((17 : ℝ) / 180) 1 = -(283 : ℝ) / 25920 := by
  rw [center_parent_mean]
  norm_num [dualExcess]

theorem radius_budget :
    dualExcess (∑ j : Fin 10, (1 : ℝ) / 10 * cost clebsch center (cuts j))
      ((17 : ℝ) / 180) 1 + (25 * ((17 : ℝ) / 180) / 2) * ((1 : ℝ) / 125) +
      25 * ((1 : ℝ) / 125) ^ 2 / 4 ≤ 0 := by
  rw [center_gap]
  norm_num

/-- A full-dimensional normalized original/apex neighborhood. All sixteen
twin weights are nonnegative with unrestricted total. -/
theorem neighborhood_menu (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hT : mass a + z = 1)
    (hr : l1 (fun v ↦ a v - center v) + |z - (1 : ℝ) / 18| ≤ (1 : ℝ) / 125) :
    MenuBound a b z := by
  obtain ⟨j, hj⟩ := completedCost_neighborhood clebsch a center b z ((1 : ℝ) / 18)
    cuts (fun _ ↦ (1 : ℝ) / 10) ((17 : ℝ) / 180) ((1 : ℝ) / 125)
    ha center_nonneg hz (by norm_num) hT center_mass (by intros; norm_num)
    (by norm_num) center_columns hr radius_budget hb
  exact ⟨cuts j, menu_member (parityIndex j), hj⟩

theorem neighborhood_graph (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hT : mass a + z = 1)
    (hr : l1 (fun v ↦ a v - center v) + |z - (1 : ℝ) / 18| ≤ (1 : ℝ) / 125) :
    ∃ d, 25 * cost (myc clebsch) (weights a b z) d ≤ (mass a + mass b + z) ^ 2 := by
  obtain ⟨c, _, hc⟩ := neighborhood_menu a b z ha hb hz hT hr
  exact ⟨coloring c (optimalTwins clebsch a z c) false, by rw [cost_optimalTwins]; exact hc⟩

/-- Homogeneity transfers the neighborhood to every positive outer scale. -/
theorem scaled_neighborhood_menu (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hT : 0 < mass a + z)
    (hr : l1 (fun v ↦ (mass a + z)⁻¹ * a v - center v) +
      |(mass a + z)⁻¹ * z - (1 : ℝ) / 18| ≤ (1 : ℝ) / 125) : MenuBound a b z := by
  have hs : 0 < (mass a + z)⁻¹ := inv_pos.mpr hT
  apply (menuBound_scale_iff a b z _ hs).mp
  apply neighborhood_menu _ _ _ (fun v ↦ mul_nonneg hs.le (ha v))
    (fun v ↦ mul_nonneg hs.le (hb v)) (mul_nonneg hs.le hz) _ hr
  rw [mass_scale, ← mul_add, inv_mul_cancel₀ hT.ne']

end
end Erdos.P23.MycielskiFreeTwinExample
