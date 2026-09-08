import P23CutPerturbation

/-! L1 estimates for exact signed cut perturbations. -/

set_option autoImplicit false

namespace Erdos.P23.CutL1

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiTemplate
noncomputable section
open scoped Classical

variable {V W I : Type} [Fintype V]

def l1 (a : V → ℝ) : ℝ := ∑ v, |a v|

theorem l1_nonneg (a : V → ℝ) : 0 ≤ l1 a := sum_nonneg (fun v _ ↦ abs_nonneg (a v))

theorem l1_of_nonneg (a : V → ℝ) (ha : ∀ v, 0 ≤ a v) : l1 a = mass a := by
  simp [l1, mass, abs_of_nonneg, ha]

theorem l1_add (a b : V → ℝ) : l1 (fun v ↦ a v + b v) ≤ l1 a + l1 b := by
  calc
    _ ≤ ∑ v, (|a v| + |b v|) := sum_le_sum (fun v _ ↦ abs_add_le _ _)
    _ = _ := sum_add_distrib

theorem l1_sub (a b : V → ℝ) : l1 (fun v ↦ a v - b v) ≤ l1 a + l1 b := by
  calc
    _ ≤ ∑ v, (|a v| + |b v|) :=
      sum_le_sum (fun v _ ↦ by simpa using abs_sub_le (a v) 0 (b v))
    _ = _ := sum_add_distrib

theorem l1_part_le (s : V → Bool) (a : V → ℝ) :
    l1 (Erdos.P23.CutPerturbation.part s a) ≤ l1 a := by
  apply sum_le_sum
  intro v _
  cases hs : s v <;> simp [Erdos.P23.CutPerturbation.part, hs]

theorem l1_pushWeight_le [Fintype W] (f : V → W) (a : V → ℝ) :
    l1 (pushWeight f a) ≤ l1 a := by
  calc
    _ ≤ ∑ w, ∑ v, |if f v = w then a v else 0| :=
      sum_le_sum (fun w _ ↦ abs_sum_le_sum_abs _ _)
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl
      intro v _
      simp only [apply_ite abs, abs_zero]
      simp

def combination [Fintype I] (a : I → ℝ) (r : I → V → ℝ) (v : V) : ℝ :=
  ∑ i, a i * r i v

theorem l1_combination_le [Fintype I] (a : I → ℝ) (r : I → V → ℝ) :
    l1 (combination a r) ≤ ∑ i, |a i| * l1 (r i) := by
  calc
    _ ≤ ∑ v, ∑ i, |a i * r i v| := sum_le_sum (fun v _ ↦ abs_sum_le_sum_abs _ _)
    _ = _ := by
      rw [sum_comm]
      simp only [abs_mul, l1, mul_sum]

theorem cost_difference (G : SimpleGraph V) (c : V → Bool) (d t : V → ℝ) :
    2 * (cost G d c - cost G t c) ≤
      (l1 d + l1 t) * l1 (fun v ↦ d v - t v) := by
  have ht (u v : V) : monoTerm G d c u v - monoTerm G t c u v ≤
      |d u - t u| * |d v| + |t u| * |d v - t v| := by
    by_cases he : G.Adj u v
    · by_cases hc : c u = c v
      · simp only [monoTerm, hc, ↓reduceIte, edgeTerm, he]
        have h1 : (d u - t u) * d v ≤ |d u - t u| * |d v| := by
          simpa [abs_mul] using le_abs_self ((d u - t u) * d v)
        have h2 : t u * (d v - t v) ≤ |t u| * |d v - t v| := by
          simpa [abs_mul] using le_abs_self (t u * (d v - t v))
        nlinarith
      · simp only [monoTerm, hc, ↓reduceIte, sub_self]
        positivity
    · simp [monoTerm, edgeTerm, he]
      positivity
  have hsum : orderedMono G d c - orderedMono G t c ≤
      l1 (fun v ↦ d v - t v) * l1 d + l1 t * l1 (fun v ↦ d v - t v) := by
    calc
      _ = ∑ u, ∑ v, (monoTerm G d c u v - monoTerm G t c u v) := by
        simp [orderedMono, sum_sub_distrib]
      _ ≤ ∑ u, ∑ v, (|d u - t u| * |d v| + |t u| * |d v - t v|) :=
        sum_le_sum (fun u _ ↦ sum_le_sum (fun v _ ↦ ht u v))
      _ = _ := by simp only [l1, sum_add_distrib, ← mul_sum, ← sum_mul]
  unfold cost
  nlinarith

theorem cost_near_flat (G : SimpleGraph V) (c : V → Bool) (d t : V → ℝ) (T E : ℝ)
    (hT : 0 ≤ T) (hE : 0 ≤ E) (hd : l1 d ≤ T) (ht : l1 t ≤ 2 * T)
    (he : l1 (fun v ↦ d v - t v) ≤ E) :
    cost G d c ≤ cost G t c + 2 * T * E := by
  have h := cost_difference G c d t
  have hp : (l1 d + l1 t) * l1 (fun v ↦ d v - t v) ≤ (3 * T) * E :=
    mul_le_mul (by linarith) he (l1_nonneg _) (by positivity)
  nlinarith [mul_nonneg hT hE]

end
end Erdos.P23.CutL1
