import P23MycielskiBoundary

/-!
# A region around uniform original weights

If each original weight is at most α and their sum A satisfies 633α ≤ 40A,
two parity orientations meet the sharp bound for arbitrary nonnegative twin
and apex weights. This is a sufficient condition within Step 4.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiSpread

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
noncomputable section
open scoped Classical

variable {V : Type} [Fintype V]

theorem cost_mono_originals (G : SimpleGraph V) (a a' : V → ℝ) (c : V → Bool)
    (ha : ∀ v, 0 ≤ a v) (haa : ∀ v, a v ≤ a' v) :
    cost G a c ≤ cost G a' c := by
  apply div_le_div_of_nonneg_right _ (by norm_num)
  apply sum_le_sum
  intro u _
  apply sum_le_sum
  intro v _
  simp only [monoTerm, edgeTerm]
  split_ifs <;> first
    | exact mul_le_mul (haa u) (haa v) (ha v) ((ha u).trans (haa u))
    | exact le_rfl

theorem profile_mono_originals (G : SimpleGraph V) (a a' : V → ℝ)
    (c : V → Bool) (v : V) (q : Bool) (haa : ∀ u, a u ≤ a' u) :
    profile G a c v q ≤ profile G a' c v q := by
  apply sum_le_sum
  intro u _
  split_ifs <;> first | exact haa u | exact le_rfl

theorem completedCost_mono_originals (G : SimpleGraph V) (a a' b : V → ℝ)
    (z : ℝ) (c : V → Bool) (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v)
    (haa : ∀ v, a v ≤ a' v) :
    completedCost G a b z c ≤ completedCost G a' b z c := by
  apply add_le_add (cost_mono_originals G a a' c ha haa)
  apply sum_le_sum
  intro v _
  apply mul_le_mul_of_nonneg_left _ (hb v)
  exact min_le_min (add_le_add le_rfl (profile_mono_originals G a a' c v false haa))
    (profile_mono_originals G a a' c v true haa)

/-- The exact low-apex identity; all three terms are nonnegative in this region. -/
theorem low_apex_identity (A B z α : ℝ) :
    (A + B + z) ^ 2 - 25 * (8 * α ^ 2 + B * (α + z / 2)) =
      (B + A - 25 * α / 2 - 21 * z / 4) ^ 2 +
        (5 / 16 : ℝ) * (2 * α + z) * (40 * A - 633 * α) +
        (5 / 16 : ℝ) * (3 * α - z) * (85 * z + 42 * α) := by ring

/-- The exact high-apex identity, including the common phase boundary. -/
theorem high_apex_identity (A B z α : ℝ) :
    (A + B + z) ^ 2 - 25 * (8 * α ^ 2 + B * (α + 3 * α / 2)) =
      (A + B - 113 * α / 4) ^ 2 +
        (25 / 16 : ℝ) * α * (40 * A - 633 * α) +
        (z - 3 * α) * (2 * (A + B) + z + 3 * α) := by ring

theorem spread_arithmetic (A B z α : ℝ)
    (hA : 0 ≤ A) (hB : 0 ≤ B) (hz : 0 ≤ z) (hα : 0 ≤ α)
    (hspread : 633 * α ≤ 40 * A) :
    25 * (8 * α ^ 2 + B * (α + min z (3 * α) / 2)) ≤ (A + B + z) ^ 2 := by
  by_cases h : z ≤ 3 * α
  · rw [min_eq_left h]
    have h1 : 0 ≤ (5 / 16 : ℝ) * (2 * α + z) * (40 * A - 633 * α) :=
      mul_nonneg (mul_nonneg (by norm_num) (by positivity)) (sub_nonneg.mpr hspread)
    have h2 : 0 ≤ (5 / 16 : ℝ) * (3 * α - z) * (85 * z + 42 * α) :=
      mul_nonneg (mul_nonneg (by norm_num) (sub_nonneg.mpr h)) (by positivity)
    have he := low_apex_identity A B z α
    linarith [sq_nonneg (B + A - 25 * α / 2 - 21 * z / 4)]
  · rw [min_eq_right (le_of_not_ge h)]
    have h1 : 0 ≤ (25 / 16 : ℝ) * α * (40 * A - 633 * α) :=
      mul_nonneg (mul_nonneg (by norm_num) hα) (sub_nonneg.mpr hspread)
    have h2 : 0 ≤ (z - 3 * α) * (2 * (A + B) + z + 3 * α) :=
      mul_nonneg (by linarith) (by positivity)
    have he := high_apex_identity A B z α
    linarith [sq_nonneg (A + B - 113 * α / 4)]

/-- A continuous region of unequal original weights, with arbitrary twins and apex. -/
theorem clebsch_nearly_uniform_originals (a b : Fin 16 → ℝ) (z α : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) (hα : 0 ≤ α)
    (haa : ∀ v, a v ≤ α) (hspread : 633 * α ≤ 40 * mass a) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch a b z c ≤
      (mass a + mass b + z) ^ 2 := by
  have he := uniform_two_cut_identity α b z hα hz
  have h0 := completedCost_mono_originals clebsch a (fun _ ↦ α) b z
    (parityCut 0) ha hb haa
  have h1 := completedCost_mono_originals clebsch a (fun _ ↦ α) b z
    (fun v ↦ !(parityCut 0 v)) ha hb haa
  have hs := spread_arithmetic (mass a) (mass b) z α
    (sum_nonneg fun v _ ↦ ha v) (sum_nonneg fun v _ ↦ hb v) hz hα hspread
  have hm : ((∃ i, parityCut 0 = parityCut i) ∨
      (∃ r, parityCut 0 = neighborhood clebsch r)) := Or.inl ⟨0, rfl⟩
  by_cases h : 25 * completedCost clebsch a b z (parityCut 0) ≤
      (mass a + mass b + z) ^ 2
  · exact ⟨parityCut 0, Or.inr ⟨parityCut 0, hm, Or.inl rfl⟩, h⟩
  · refine ⟨fun v ↦ !(parityCut 0 v), Or.inr ⟨parityCut 0, hm, Or.inr rfl⟩, ?_⟩
    nlinarith

end
end Erdos.P23.MycielskiSpread
