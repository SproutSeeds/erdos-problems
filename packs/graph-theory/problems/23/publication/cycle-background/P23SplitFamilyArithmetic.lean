import P23LocalPhaseArithmetic

/-! Quantitative stability arithmetic for whole split equality families. -/

set_option autoImplicit false

namespace Erdos.P23.SplitFamilyArithmetic

open Finset
open Erdos.P23.WeightedNeighborhood Erdos.P23.LocalPhaseArithmetic

theorem coordinate_bound (U : Fin 5 → ℝ) (D e : ℝ) (hD : 0 ≤ D) (he : 0 ≤ e)
    (hm : mass U = -D) (h : ∀ i, -2 * D - e ≤ U i + U (next i)) :
    ∀ i, |U i| ≤ 5 * D + 3 * e := by
  have hsum : U 0 + U 1 + U 2 + U 3 + U 4 = -D := by
    simpa [mass, Fin.sum_univ_succ, add_assoc] using hm
  have h0 := h 0
  have h1 := h 1
  have h2 := h 2
  have h3 := h 3
  have h4 := h 4
  change -2 * D - e ≤ U 0 + U 1 at h0
  change -2 * D - e ≤ U 1 + U 2 at h1
  change -2 * D - e ≤ U 2 + U 3 at h2
  change -2 * D - e ≤ U 3 + U 4 at h3
  change -2 * D - e ≤ U 4 + U 0 at h4
  intro i
  fin_cases i
  · change |U 0| ≤ 5 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 1| ≤ 5 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 2| ≤ 5 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 3| ≤ 5 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 4| ≤ 5 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩

theorem profile_defect_bound (P A sigma m target eta : ℝ)
    (hm : 0 ≤ m) (hm1 : m ≤ 1) (hA : A ≤ target)
    (hgap : eta ≤ target - A + sigma) (hP : P ≤ A - m * sigma) :
    P ≤ target - m * eta := by
  have h1 := mul_le_mul_of_nonneg_left hgap hm
  have h2 := mul_nonneg (sub_nonneg.mpr hm1) (sub_nonneg.mpr hA)
  nlinarith

/-- Five class cuts and one polar cut mixture give a radius proportional
to the smallest positive reference weight. -/
theorem local_split_bound (f U : Fin 5 → ℝ) (P D T m : ℝ)
    (hD : 0 ≤ D) (hT : 0 ≤ T) (hm : 0 < m) (hm1 : m ≤ 1)
    (hsmall : T ≤ m / 2000) (hsum : mass U = -D)
    (hf : ∀ i, f i ≤ 1 + U i + U (next i) + 2 * D +
      2 * T * (D + ∑ j, |U j|))
    (hP : P ≤ 1 - (m / 15) * D + 2 * T * (D + ∑ j, |U j|)) :
    (∃ i, f i ≤ 1) ∨ P ≤ 1 := by
  let E := D + ∑ j, |U j|
  let e := 2 * T * E
  have hE : 0 ≤ E := add_nonneg hD (sum_nonneg (fun j _ ↦ abs_nonneg (U j)))
  have he : 0 ≤ e := mul_nonneg (mul_nonneg (by norm_num) hT) hE
  by_contra hn
  push_neg at hn
  rcases hn with ⟨hnf, hnP⟩
  have hpair (i : Fin 5) : -2 * D - e ≤ U i + U (next i) := by
    have hi := hf i
    change f i ≤ 1 + U i + U (next i) + 2 * D + e at hi
    linarith [hnf i]
  have hcoord := coordinate_bound U D e hD he hsum hpair
  have hEb : E ≤ 26 * D + 15 * e := by
    have h := sum_le_sum (fun i (_ : i ∈ (univ : Finset (Fin 5))) ↦ hcoord i)
    norm_num at h
    dsimp only [E]
    linarith
  change P ≤ 1 - (m / 15) * D + e at hP
  have hDb : m * D ≤ 15 * e := by nlinarith
  have hmb : m * E ≤ 405 * e := by
    have h1 := mul_le_mul_of_nonneg_left hEb hm.le
    have h2 := mul_nonneg (sub_nonneg.mpr hm1) he
    nlinarith
  have hzero : E = 0 := by
    have hsmallE := mul_nonneg (sub_nonneg.mpr hsmall) hE
    dsimp only [e] at hmb
    have hp : m * E = 0 := le_antisymm (by nlinarith) (mul_nonneg hm.le hE)
    exact (mul_eq_zero.mp hp).resolve_left (ne_of_gt hm)
  have hezero : e = 0 := by simp only [e, hzero, mul_zero]
  nlinarith [mul_nonneg hm.le hD]

end Erdos.P23.SplitFamilyArithmetic
