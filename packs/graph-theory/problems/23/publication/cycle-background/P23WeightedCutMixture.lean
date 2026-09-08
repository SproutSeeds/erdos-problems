import P23SignedCutCertificate
import P23ClassProfile

/-! Convex cut means and exact quadratic control with signed flat coordinates. -/

set_option autoImplicit false

namespace Erdos.P23.WeightedCutMixture

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut
open Erdos.P23.CutPerturbation Erdos.P23.CutL1 Erdos.P23.SignedCutCertificate
noncomputable section
open scoped Classical

variable {V M I : Type} [Fintype V] [Fintype M] [Fintype I]

def meanCost (G : SimpleGraph V) (c : M → V → Bool) (lam : M → ℝ) (w : V → ℝ) : ℝ :=
  ∑ k, lam k * cost G w (c k)

def meanProfile (G : SimpleGraph V) (c : M → V → Bool) (lam : M → ℝ) (w : V → ℝ) (v : V) : ℝ :=
  ∑ k, lam k * profile G w (c k) v (c k v)

def meanPair (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool)
    (lam : M → ℝ) (r s : V → ℝ) : ℝ := ∑ k, lam k * pair G (c k) r s

theorem linear_mean (G : SimpleGraph V) (c : M → V → Bool) (lam : M → ℝ) (w d : V → ℝ) :
    (∑ k, lam k * linearCost G w d (c k)) = ∑ v, d v * meanProfile G c lam w v := by
  simp only [linearCost, meanProfile, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro v _
  apply sum_congr rfl
  intro k _
  ring

theorem mean_expansion (G : SimpleGraph V) (c : M → V → Bool) (lam : M → ℝ) (w d : V → ℝ) :
    meanCost G c lam (fun v ↦ w v + d v) = meanCost G c lam w +
      (∑ v, d v * meanProfile G c lam w v) + meanCost G c lam d := by
  have he (k : M) := cost_expansion G w d (c k) 1
  simp only [one_mul, one_pow] at he
  simp only [meanCost, he, mul_add, sum_add_distrib, linear_mean]

theorem mean_self (G : SimpleGraph V) (c : M → V → Bool) (lam : M → ℝ) (w : V → ℝ) :
    (∑ v, w v * meanProfile G c lam w v) = 2 * meanCost G c lam w := by
  rw [← linear_mean]
  simp only [linear_self, meanCost, mul_sum]
  apply sum_congr rfl
  intro k _
  ring

theorem mean_near_flat (G : SimpleGraph V) (c : M → V → Bool) (lam : M → ℝ) (d t : V → ℝ)
    (hl : ∀ k, 0 ≤ lam k) (hs : ∑ k, lam k = 1) (T E : ℝ)
    (hT : 0 ≤ T) (hE : 0 ≤ E) (hd : l1 d ≤ T) (ht : l1 t ≤ 2 * T)
    (he : l1 (fun v ↦ d v - t v) ≤ E) :
    meanCost G c lam d ≤ meanCost G c lam t + 2 * T * E := by
  calc
    _ ≤ ∑ k, lam k * (cost G t (c k) + 2 * T * E) :=
      sum_le_sum (fun k _ ↦ mul_le_mul_of_nonneg_left
        (cost_near_flat G (c k) d t T E hT hE hd ht he) (hl k))
    _ = _ := by simp only [meanCost, mul_add, sum_add_distrib, ← sum_mul, hs, one_mul]

theorem exists_cost_le_mean [Nonempty M] (G : SimpleGraph V) (c : M → V → Bool)
    (lam : M → ℝ) (w : V → ℝ) (hl : ∀ k, 0 ≤ lam k) (hs : ∑ k, lam k = 1) :
    ∃ k, cost G w (c k) ≤ meanCost G c lam w := by
  obtain ⟨k, _, hk⟩ := exists_min_image (univ : Finset M) (fun j ↦ cost G w (c j)) univ_nonempty
  refine ⟨k, ?_⟩
  calc
    _ = ∑ j, lam j * cost G w (c k) := by rw [← sum_mul, hs, one_mul]
    _ ≤ _ := sum_le_sum (fun j _ ↦ mul_le_mul_of_nonneg_left (hk j (mem_univ j)) (hl j))

theorem mean_combination (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool)
    (lam : M → ℝ) (a : I → ℝ) (r : I → V → ℝ) :
    2 * meanCost G c lam (combination a r) = ∑ i, ∑ j, a i * a j * meanPair G c lam (r i) (r j) := by
  have he : 2 * meanCost G c lam (combination a r) =
      ∑ k, lam k * pair G (c k) (combination a r) (combination a r) := by
    simp only [meanCost, mul_sum, pair_self]
    apply sum_congr rfl
    intro k _
    ring
  rw [he]
  simp only [pair_combination, mul_sum, meanPair]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  apply sum_congr rfl
  intro k _
  ring

theorem signed_flat_bound (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool)
    (lam : M → ℝ) (a : I → ℝ) (r : I → V → ℝ) (active : I → Bool)
    (ha : ∀ i, active i = false → 0 ≤ a i)
    (hz : ∀ i j, active i = true ∨ active j = true → meanPair G c lam (r i) (r j) = 0)
    (hn : ∀ i j, meanPair G c lam (r i) (r j) ≤ 0) :
    meanCost G c lam (combination a r) ≤ 0 := by
  have h : 2 * meanCost G c lam (combination a r) ≤ 0 := by
    rw [mean_combination]
    apply sum_nonpos
    intro i _
    apply sum_nonpos
    intro j _
    cases hi : active i
    · cases hj : active j
      · exact mul_nonpos_of_nonneg_of_nonpos (mul_nonneg (ha i hi) (ha j hj)) (hn i j)
      · rw [hz i j (Or.inr hj), mul_zero]
    · rw [hz i j (Or.inl hi), mul_zero]
  linarith

def count (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool) (n : M → ℕ) (v u : V) : ℤ :=
  ∑ k, (n k : ℤ) * coefficient G (c k) v u

def pairCount (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool)
    (n : M → ℕ) (r s : V → ℤ) : ℤ := ∑ k, (n k : ℤ) * pairInt G (c k) r s

theorem mean_pair_count (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool)
    (n : M → ℕ) (D : ℝ) (r s : V → ℤ) :
    meanPair G c (fun k ↦ (n k : ℝ) / D) (fun v ↦ (r v : ℝ)) (fun v ↦ (s v : ℝ)) =
      (pairCount G c n r s : ℝ) / D := by
  simp only [meanPair, pairCount, pair_cast, Int.cast_sum, Int.cast_mul, Int.cast_natCast,
    div_mul_eq_mul_div, sum_div]

theorem profile_coeff (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (w : V → ℝ) (v : V) :
    profile G w c v (c v) = ∑ u, w u * (coefficient G c v u : ℝ) := by
  apply sum_congr rfl
  intro u _
  by_cases ha : G.Adj v u <;> by_cases hc : c v = c u <;>
    simp [coefficient, ha, hc, eq_comm]

theorem mean_profile_count (G : SimpleGraph V) [DecidableRel G.Adj] (c : M → V → Bool)
    (n : M → ℕ) (D : ℝ) (w : V → ℝ) (v : V) :
    meanProfile G c (fun k ↦ (n k : ℝ) / D) w v =
      Erdos.P23.ClassProfile.linearForm (fun u ↦ (count G c n v u : ℝ)) w / D := by
  have hlin : (∑ k, (n k : ℝ) * profile G w (c k) v (c k v)) =
      Erdos.P23.ClassProfile.linearForm (fun u ↦ (count G c n v u : ℝ)) w := by
    simp only [profile_coeff, Erdos.P23.ClassProfile.linearForm, count,
      Int.cast_sum, Int.cast_mul, Int.cast_natCast, mul_sum]
    rw [sum_comm]
    apply sum_congr rfl
    intro u _
    apply sum_congr rfl
    intro k _
    ring
  calc
    _ = (∑ k, (n k : ℝ) * profile G w (c k) v (c k v)) / D := by
      simp only [meanProfile, div_mul_eq_mul_div, sum_div]
    _ = _ := by rw [hlin]

end
end Erdos.P23.WeightedCutMixture
