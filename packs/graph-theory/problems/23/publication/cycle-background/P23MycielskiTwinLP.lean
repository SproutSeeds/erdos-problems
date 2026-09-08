import P23MycielskiCut

/-!
# Soundness of exact dual certificates for the Mycielski twin-weight LP

The generic certificate proves a bound for every nonnegative real twin
distribution at fixed original/apex weights. The independent Python checker
instantiates its rational hypotheses. No all-outer-parameter bound is assumed
implicitly or proved here, and the simplex implementation is outside Lean.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiTwinLP

open Finset SimpleGraph
open Erdos.P23.MycielskiCut Erdos.P23.MycielskiTemplate
noncomputable section
open scoped Classical

variable {J V : Type} [Fintype J] [Fintype V]

def rowValue (p : J → ℝ) (m : J → V → ℝ) (b : V → ℝ) (j : J) : ℝ :=
  p j + ∑ v, m j v * b v

theorem weighted_row_sum (p : J → ℝ) (m : J → V → ℝ) (b : V → ℝ) (mix : J → ℝ) :
    (∑ j, mix j * rowValue p m b j) =
      (∑ j, mix j * p j) + ∑ v, b v * (∑ j, mix j * m j v) := by
  simp only [rowValue, mul_add, sum_add_distrib, mul_sum]
  congr 1
  rw [sum_comm]
  apply sum_congr rfl
  intro v _
  apply sum_congr rfl
  intro j _
  ring

/-- A probability mixture of cuts and one column bound per twin give an upper
bound valid for every real distribution with the prescribed total mass. -/
theorem exists_row_le_dual [Nonempty J]
    (p : J → ℝ) (m : J → V → ℝ) (mix : J → ℝ) (ν B : ℝ)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j * m j v) ≤ ν)
    (b : V → ℝ) (hb : ∀ v, 0 ≤ b v) (hmass : ∑ v, b v = B) :
    ∃ j, rowValue p m b j ≤ (∑ i, mix i * p i) + ν * B := by
  obtain ⟨j, _, hj⟩ := exists_min_image univ (rowValue p m b) univ_nonempty
  have hmin : rowValue p m b j ≤ ∑ i, mix i * rowValue p m b i := by
    calc
      _ = (∑ i, mix i) * rowValue p m b j := by rw [hsum, one_mul]
      _ = ∑ i, mix i * rowValue p m b j := by rw [sum_mul]
      _ ≤ _ := sum_le_sum (fun i _ ↦ mul_le_mul_of_nonneg_left (hj i (mem_univ i)) (hmix i))
  refine ⟨j, hmin.trans ?_⟩
  rw [weighted_row_sum]
  apply add_le_add le_rfl
  calc
    _ ≤ ∑ v, b v * ν := sum_le_sum (fun v _ ↦ mul_le_mul_of_nonneg_left (hcol v) (hb v))
    _ = ν * B := by rw [← sum_mul, hmass, mul_comm]

/-- Matching primal and dual values characterize the worst value: one
feasible distribution forces every row above L, and every feasible
distribution admits a row at most L. -/
theorem matching_certificate [Nonempty J]
    (p : J → ℝ) (m : J → V → ℝ) (mix : J → ℝ) (ν B L : ℝ)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j * m j v) ≤ ν)
    (bStar : V → ℝ) (hbStar : ∀ v, 0 ≤ bStar v) (hmass : ∑ v, bStar v = B)
    (hlower : ∀ j, L ≤ rowValue p m bStar j)
    (hmatch : (∑ j, mix j * p j) + ν * B = L) :
    ((∀ v, 0 ≤ bStar v) ∧ (∑ v, bStar v = B) ∧ ∀ j, L ≤ rowValue p m bStar j) ∧
      ∀ b : V → ℝ, (∀ v, 0 ≤ b v) → (∑ v, b v = B) → ∃ j, rowValue p m b j ≤ L := by
  refine ⟨⟨hbStar, hmass, hlower⟩, ?_⟩
  intro b hb hm
  simpa only [hmatch] using exists_row_le_dual p m mix ν B hmix hsum hcol b hb hm

omit [Fintype J] in
/-- The row coefficients are exactly the previously formalized completion
formula. Apex-one rows are represented by complementing parent colors. -/
theorem completedCost_affine (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (cuts : J → V → Bool) (j : J) :
    completedCost G a b z (cuts j) =
      rowValue (fun i ↦ cost G a (cuts i))
        (fun i v ↦ min (z + profile G a (cuts i) v false) (profile G a (cuts i) v true)) b j := by
  simp only [completedCost, rowValue, mul_comm]

theorem completedCost_le_dual [Nonempty J]
    (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ) (cuts : J → V → Bool)
    (mix : J → ℝ) (ν B : ℝ) (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j *
      min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true)) ≤ ν)
    (hb : ∀ v, 0 ≤ b v) (hmass : ∑ v, b v = B) :
    ∃ j, completedCost G a b z (cuts j) ≤ (∑ i, mix i * cost G a (cuts i)) + ν * B := by
  simpa only [completedCost_affine] using
    exists_row_le_dual (fun i ↦ cost G a (cuts i))
      (fun i v ↦ min (z + profile G a (cuts i) v false) (profile G a (cuts i) v true))
      mix ν B hmix hsum hcol b hb hmass

/-- The certified upper bound is attained or improved by an actual graph
cut. It holds for every b satisfying the explicit mass/sign hypotheses. -/
theorem exists_graph_cut_le_dual [Nonempty J]
    (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ) (cuts : J → V → Bool)
    (mix : J → ℝ) (ν B : ℝ) (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j *
      min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true)) ≤ ν)
    (hb : ∀ v, 0 ≤ b v) (hmass : ∑ v, b v = B) :
    ∃ d, cost (myc G) (weights a b z) d ≤ (∑ i, mix i * cost G a (cuts i)) + ν * B := by
  obtain ⟨j, hj⟩ := completedCost_le_dual G a b z cuts mix ν B hmix hsum hcol hb hmass
  exact ⟨coloring (cuts j) (optimalTwins G a z (cuts j)) false, by rw [cost_optimalTwins]; exact hj⟩

end
end Erdos.P23.MycielskiTwinLP
