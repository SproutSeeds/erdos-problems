import P23WeightedCutMixture
import P23MycielskiTwinLP

/-! Nonnegative quadratic cones and common-mixture closure over all twin allocations. -/

set_option autoImplicit false

namespace Erdos.P23.QuadraticConeCertificate

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.CutL1 Erdos.P23.SignedCutCertificate Erdos.P23.WeightedCutMixture
open Erdos.P23.MycielskiTwinLP
noncomputable section
open scoped Classical

variable {V M I : Type} [Fintype V] [Fintype M] [Fintype I]

omit [Fintype M] in
theorem combination_mass (a : I → ℝ) (r : I → V → ℝ) :
    mass (combination a r) = ∑ i, a i * mass (r i) := by
  simp only [mass, combination]
  rw [sum_comm]
  simp only [mul_sum]

theorem mean_cone_bound (G : SimpleGraph V) [DecidableRel G.Adj]
    (cuts : M → V → Bool) (mix : M → ℝ) (a : I → ℝ) (r : I → V → ℝ)
    (ha : ∀ i, 0 ≤ a i)
    (hp : ∀ i j, 25 * meanPair G cuts mix (r i) (r j) ≤ 2 * mass (r i) * mass (r j)) :
    25 * meanCost G cuts mix (combination a r) ≤ mass (combination a r) ^ 2 := by
  have he : 25 * (2 * meanCost G cuts mix (combination a r)) ≤ 2 * mass (combination a r) ^ 2 := by
    rw [mean_combination, mul_sum]
    calc
      _ ≤ ∑ i, ∑ j, a i * a j * (2 * mass (r i) * mass (r j)) := by
        apply sum_le_sum
        intro i _
        rw [mul_sum]
        apply sum_le_sum
        intro j _
        have h := mul_le_mul_of_nonneg_left (hp i j) (mul_nonneg (ha i) (ha j))
        nlinarith
      _ = _ := by
        rw [combination_mass, pow_two]
        simp only [mul_sum, sum_mul]
        apply sum_congr rfl
        intro i _
        apply sum_congr rfl
        intro j _
        ring
  linarith

theorem actual_cone_bound [Nonempty M] (G : SimpleGraph V) [DecidableRel G.Adj]
    (cuts : M → V → Bool) (mix : M → ℝ) (a : I → ℝ) (r : I → V → ℝ)
    (hm : ∀ k, 0 ≤ mix k) (hs : ∑ k, mix k = 1) (ha : ∀ i, 0 ≤ a i)
    (hp : ∀ i j, 25 * meanPair G cuts mix (r i) (r j) ≤ 2 * mass (r i) * mass (r j)) :
    ∃ k, 25 * cost G (combination a r) (cuts k) ≤ mass (combination a r) ^ 2 := by
  obtain ⟨k, hk⟩ := exists_cost_le_mean G cuts mix (combination a r) hm hs
  have he := mean_cone_bound G cuts mix a r ha hp
  exact ⟨k, by linarith⟩

omit [Fintype I] in
theorem exists_row_le_vertex_bounds [Nonempty M] [Nonempty V]
    (p : M → ℝ) (m : M → V → ℝ) (mix : M → ℝ) (B K : ℝ)
    (hm : ∀ k, 0 ≤ mix k) (hs : ∑ k, mix k = 1)
    (hv : ∀ v, (∑ k, mix k * p k) + B * (∑ k, mix k * m k v) ≤ K)
    (b : V → ℝ) (hb : ∀ v, 0 ≤ b v) (hB : ∑ v, b v = B) :
    ∃ k, rowValue p m b k ≤ K := by
  obtain ⟨v, _, hvmax⟩ := exists_max_image (univ : Finset V) (fun v ↦ ∑ k, mix k * m k v) univ_nonempty
  obtain ⟨k, hk⟩ := exists_row_le_dual p m mix (∑ k, mix k * m k v) B hm hs
    (fun u ↦ hvmax u (mem_univ u)) b hb hB
  exact ⟨k, hk.trans (by simpa only [mul_comm] using hv v)⟩

omit [Fintype I] in
theorem fixed_completion_vertex_bound [Nonempty M] [Nonempty V] [DecidableEq V]
    (G : SimpleGraph V) (a b : V → ℝ) (z B K : ℝ)
    (cuts twins : M → V → Bool) (mix : M → ℝ)
    (hm : ∀ k, 0 ≤ mix k) (hs : ∑ k, mix k = 1)
    (hb : ∀ v, 0 ≤ b v) (hB : mass b = B)
    (hv : ∀ v, meanCost (myc G) (fun k ↦ coloring (cuts k) (twins k) false) mix
      (weights a (fun u ↦ if u = v then B else 0) z) ≤ K) :
    ∃ k, completedCost G a b z (cuts k) ≤ K := by
  let p := fun k ↦ cost G a (cuts k)
  let m := fun k v ↦ if twins k v = false then z + profile G a (cuts k) v false
    else profile G a (cuts k) v true
  have he (v : V) : (∑ k, mix k * p k) + B * (∑ k, mix k * m k v) ≤ K := by
    have hh := hv v
    simp only [meanCost, cost_coloring, ite_mul, zero_mul, sum_ite_eq', mem_univ,
      ↓reduceIte, mul_add, sum_add_distrib] at hh
    convert hh using 1
    simp only [p, m, mul_sum]
    congr 1
    apply sum_congr rfl
    intro k _
    ring
  obtain ⟨k, hk⟩ := exists_row_le_vertex_bounds p m mix B K hm hs he b hb hB
  have hf := completedCost_le_coloring G a b z hb (cuts k) (twins k)
  rw [cost_coloring] at hf
  have hrow : rowValue p m b k = cost G a (cuts k) + ∑ v, b v *
      (if twins k v = false then z + profile G a (cuts k) v false else profile G a (cuts k) v true) := by
    simp only [rowValue, p, m, mul_comm]
  rw [hrow] at hk
  exact ⟨k, hf.trans hk⟩

end
end Erdos.P23.QuadraticConeCertificate
