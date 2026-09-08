import P23CutPerturbation

/-! Quantitative local control from five phases and a strict transverse margin. -/

set_option autoImplicit false

namespace Erdos.P23.LocalPhaseArithmetic

open Finset
open Erdos.P23.WeightedNeighborhood

def next (i : Fin 5) : Fin 5 := Fin.ofNat 5 (i.val + 1)

theorem pair_sum (U : Fin 5 → ℝ) :
    (∑ i, (U i + U (next i))) = 2 * mass U := by
  simp only [mass, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
  change (U 0 + U 1) + ((U 1 + U 2) + ((U 2 + U 3) + ((U 3 + U 4) + (U 4 + U 0)))) =
    2 * (U 0 + (U 1 + (U 2 + (U 3 + U 4))))
  ring

theorem coordinate_bound (U : Fin 5 → ℝ) (D e : ℝ) (hD : 0 ≤ D) (he : 0 ≤ e)
    (hm : mass U = -D) (h : ∀ i, -D - e ≤ U i + U (next i)) :
    ∀ i, |U i| ≤ 2 * D + 3 * e := by
  have hsum : U 0 + U 1 + U 2 + U 3 + U 4 = -D := by
    simpa [mass, Fin.sum_univ_succ, add_assoc] using hm
  have h0 := h 0
  have h1 := h 1
  have h2 := h 2
  have h3 := h 3
  have h4 := h 4
  change -D - e ≤ U 0 + U 1 at h0
  change -D - e ≤ U 1 + U 2 at h1
  change -D - e ≤ U 2 + U 3 at h2
  change -D - e ≤ U 3 + U 4 at h3
  change -D - e ≤ U 4 + U 0 at h4
  intro i
  fin_cases i
  · change |U 0| ≤ 2 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 1| ≤ 2 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 2| ≤ 2 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 3| ≤ 2 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · change |U 4| ≤ 2 * D + 3 * e
    exact abs_le.mpr ⟨by linarith, by linarith⟩

theorem local_phase_bound (f U B : Fin 5 → ℝ) (D T : ℝ)
    (hD : 0 ≤ D) (hT : 0 ≤ T) (hsmall : T ≤ (1 : ℝ) / 500)
    (hm : mass U = -D) (hB : ∀ i, B i ≤ D) (hsB : mass B ≤ 3 * D / 2)
    (hf : ∀ i, f i ≤ 1 + (U i + U (next i)) + B i +
      2 * T * (D + ∑ j, |U j|)) :
    ∃ i, f i ≤ 1 := by
  let E := D + ∑ j, |U j|
  let e := 2 * T * E
  have hE : 0 ≤ E := add_nonneg hD (sum_nonneg (fun j _ ↦ abs_nonneg (U j)))
  have he : 0 ≤ e := mul_nonneg (mul_nonneg (by norm_num) hT) hE
  by_contra hn
  push_neg at hn
  have hpair (i : Fin 5) : -D - e ≤ U i + U (next i) := by
    have hi := hf i
    change f i ≤ 1 + (U i + U (next i)) + B i + e at hi
    linarith [hn i, hB i]
  have hcoord := coordinate_bound U D e hD he hm hpair
  have habs : (∑ i, |U i|) ≤ 10 * D + 15 * e := by
    have h := sum_le_sum (fun i (_ : i ∈ (univ : Finset (Fin 5))) ↦ hcoord i)
    norm_num at h
    linarith
  have hupper : mass f ≤ 5 + 2 * mass U + mass B + 5 * e := by
    calc
      _ ≤ ∑ i, (1 + (U i + U (next i)) + B i + e) :=
        sum_le_sum (fun i _ ↦ hf i)
      _ = _ := by
        rw [sum_add_distrib, sum_add_distrib, sum_add_distrib, pair_sum]
        simp [mass]
  have hstrict : 5 < mass f := by
    have h := sum_lt_sum (fun i (_ : i ∈ (univ : Finset (Fin 5))) ↦ (hn i).le)
      ⟨0, mem_univ 0, hn 0⟩
    simpa [mass] using h
  have hDb : D ≤ 10 * e := by linarith
  have hEb : E ≤ 125 * e := by dsimp only [E]; linarith
  have hzero : E = 0 := by
    have hs := mul_nonneg hE (sub_nonneg.mpr hsmall)
    dsimp only [e] at hEb
    nlinarith
  have hezero : e = 0 := by simp [e, hzero]
  linarith

end Erdos.P23.LocalPhaseArithmetic
