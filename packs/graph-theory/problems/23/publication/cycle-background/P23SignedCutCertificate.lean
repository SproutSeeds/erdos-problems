import P23CutL1

/-! Exact signed quadratic certificates on a finitely generated cone. -/

set_option autoImplicit false

namespace Erdos.P23.SignedCutCertificate

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut Erdos.P23.CutL1
noncomputable section
open scoped Classical

variable {V I : Type} [Fintype V] [Fintype I]

def coefficient (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (u v : V) : ℤ :=
  if G.Adj u v ∧ c u = c v then 1 else 0

def pair (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (r s : V → ℝ) : ℝ :=
  ∑ u, r u * ∑ v, s v * (coefficient G c u v : ℝ)

def pairInt (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (r s : V → ℤ) : ℤ :=
  ∑ u, r u * ∑ v, s v * coefficient G c u v

theorem pair_cast (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (r s : V → ℤ) :
    pair G c (fun v ↦ (r v : ℝ)) (fun v ↦ (s v : ℝ)) = (pairInt G c r s : ℝ) := by
  simp only [pair, pairInt, Int.cast_sum, Int.cast_mul]

theorem pair_self (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (w : V → ℝ) :
    pair G c w w = 2 * cost G w c := by
  have h : pair G c w w = orderedMono G w c := by
    simp only [pair, orderedMono, mul_sum]
    apply sum_congr rfl
    intro u _
    apply sum_congr rfl
    intro v _
    by_cases ha : G.Adj u v <;> by_cases hc : c u = c v <;>
      simp [coefficient, monoTerm, edgeTerm, ha, hc]
  rw [h]
  unfold cost
  ring

theorem combination_pairing (a : I → ℝ) (r : I → V → ℝ) (f : V → ℝ) :
    (∑ v, combination a r v * f v) = ∑ i, a i * ∑ v, r i v * f v := by
  simp only [combination, sum_mul]
  rw [sum_comm]
  simp only [mul_sum, mul_assoc]

theorem pair_combination_left (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool)
    (a : I → ℝ) (r : I → V → ℝ) (s : V → ℝ) :
    pair G c (combination a r) s = ∑ i, a i * pair G c (r i) s :=
  combination_pairing a r _

theorem pair_combination_right (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool)
    (a : I → ℝ) (r : I → V → ℝ) (s : V → ℝ) :
    pair G c s (combination a r) = ∑ i, a i * pair G c s (r i) := by
  unfold pair
  simp only [combination_pairing, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro u _
  ring

theorem pair_combination (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool)
    (a : I → ℝ) (r : I → V → ℝ) :
    pair G c (combination a r) (combination a r) =
      ∑ i, ∑ j, a i * a j * pair G c (r i) (r j) := by
  rw [pair_combination_left]
  simp only [pair_combination_right, mul_sum, mul_assoc]

theorem two_cut_flat_bound (G : SimpleGraph V) [DecidableRel G.Adj] (c d : V → Bool)
    (a : I → ℝ) (r : I → V → ℤ) (ha : ∀ i, 0 ≤ a i)
    (h : ∀ i j, pairInt G c (r i) (r j) + pairInt G d (r i) (r j) ≤ 0) :
    cost G (combination a (fun i v ↦ (r i v : ℝ))) c +
      cost G (combination a (fun i v ↦ (r i v : ℝ))) d ≤ 0 := by
  let t := combination a (fun i v ↦ (r i v : ℝ))
  have he : 2 * cost G t c + 2 * cost G t d =
      ∑ i, ∑ j, a i * a j *
        (pair G c (fun v ↦ (r i v : ℝ)) (fun v ↦ (r j v : ℝ)) +
          pair G d (fun v ↦ (r i v : ℝ)) (fun v ↦ (r j v : ℝ))) := by
    rw [← pair_self, ← pair_self]
    simp only [t, pair_combination, mul_add, sum_add_distrib]
  have hb : 2 * cost G t c + 2 * cost G t d ≤ 0 := by
    rw [he]
    apply sum_nonpos
    intro i _
    apply sum_nonpos
    intro j _
    apply mul_nonpos_of_nonneg_of_nonpos (mul_nonneg (ha i) (ha j))
    rw [pair_cast, pair_cast]
    exact_mod_cast h i j
  change cost G t c + cost G t d ≤ 0
  linarith

end
end Erdos.P23.SignedCutCertificate
