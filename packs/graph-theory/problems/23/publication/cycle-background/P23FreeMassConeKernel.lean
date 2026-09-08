import P23FreeMassConeArithmetic
import P23QuadraticConeCertificate

/-! Graph soundness for finite free-mass cells. A fixed linear completion
branch bounds each actual profile minimum throughout the cone. The number
of rays, cuts, twins and square terms is arbitrary. -/

set_option autoImplicit false

namespace Erdos.P23.FreeMassConeKernel

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiTemplate Erdos.P23.CutL1
open Erdos.P23.WeightedCutMixture Erdos.P23.QuadraticConeCertificate
open Erdos.P23.MycielskiFreeTwinMass Erdos.P23.FreeMassConeArithmetic
noncomputable section
open scoped Classical

variable {I J V K : Type} [Fintype I] [Fintype J] [Fintype V] [Fintype K]

def selectedProfile (G : SimpleGraph V) (a : V → ℝ) (z : ℝ)
    (c : V → Bool) (v : V) (q : Bool) : ℝ :=
  if q then profile G a c v true else z + profile G a c v false

theorem min_le_selected (G : SimpleGraph V) (a : V → ℝ) (z : ℝ)
    (c : V → Bool) (v : V) (q : Bool) :
    min (z + profile G a c v false) (profile G a c v true) ≤
      selectedProfile G a z c v q := by
  cases q
  · exact min_le_left _ _
  · exact min_le_right _ _

theorem profile_combination (G : SimpleGraph V) (r : I → V → ℝ)
    (a : I → ℝ) (c : V → Bool) (v : V) (q : Bool) :
    profile G (combination a r) c v q = ∑ i, a i * profile G (r i) c v q := by
  have ht (u : V) : (if G.Adj v u ∧ c u = q then ∑ i, a i * r i u else 0) =
      ∑ i, a i * (if G.Adj v u ∧ c u = q then r i u else 0) := by
    by_cases h : G.Adj v u ∧ c u = q <;> simp [h]
  simp only [profile, combination, ht, mul_sum]
  rw [sum_comm]

theorem selectedProfile_combination (G : SimpleGraph V) (r : I → V → ℝ)
    (z a : I → ℝ) (c : V → Bool) (v : V) (q : Bool) :
    selectedProfile G (combination a r) (∑ i, a i * z i) c v q =
      ∑ i, a i * selectedProfile G (r i) (z i) c v q := by
  cases q <;> simp only [selectedProfile, Bool.false_eq_true, if_false, if_true,
    profile_combination, mul_add, sum_add_distrib]

theorem mean_selected_combination (G : SimpleGraph V) (r : I → V → ℝ)
    (z a : I → ℝ) (cuts twins : J → V → Bool) (mix : J → ℝ) (v : V) :
    (∑ j, mix j * selectedProfile G (combination a r) (∑ i, a i * z i)
      (cuts j) v (twins j v)) =
    ∑ i, a i * (∑ j, mix j * selectedProfile G (r i) (z i) (cuts j) v (twins j v)) := by
  simp only [selectedProfile_combination, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro j _
  ring

theorem cell_column_bound (G : SimpleGraph V) (r : I → V → ℝ)
    (z κ : I → ℝ) (cuts twins : J → V → Bool) (mix : J → ℝ)
    (hm : ∀ j, 0 ≤ mix j)
    (hc : ∀ i v, (∑ j, mix j * selectedProfile G (r i) (z i) (cuts j) v (twins j v)) ≤ κ i)
    (a : I → ℝ) (ha : ∀ i, 0 ≤ a i) (v : V) :
    (∑ j, mix j * min ((∑ i, a i * z i) + profile G (combination a r) (cuts j) v false)
      (profile G (combination a r) (cuts j) v true)) ≤ ∑ i, a i * κ i := by
  calc
    _ ≤ ∑ j, mix j * selectedProfile G (combination a r) (∑ i, a i * z i)
        (cuts j) v (twins j v) := sum_le_sum (fun j _ ↦
      mul_le_mul_of_nonneg_left (min_le_selected G _ _ (cuts j) v (twins j v)) (hm j))
    _ = _ := mean_selected_combination G r z a cuts twins mix v
    _ ≤ _ := sum_le_sum (fun i _ ↦ mul_le_mul_of_nonneg_left (hc i v) (ha i))

theorem parent_mean_combination (G : SimpleGraph V) [DecidableRel G.Adj]
    (r : I → V → ℝ) (cuts : J → V → Bool) (mix : J → ℝ) (P : I → I → ℝ)
    (hp : ∀ i j, meanPair G cuts mix (r i) (r j) = 2 * P i j) (a : I → ℝ) :
    meanCost G cuts mix (combination a r) = quad P a := by
  have he := mean_combination G cuts mix a r
  simp only [hp] at he
  have ht : (∑ i, ∑ j, a i * a j * (2 * P i j)) = 2 * quad P a := by
    simp only [quad, mul_sum]
    apply sum_congr rfl
    intro i _
    apply sum_congr rfl
    intro j _
    ring
  rw [ht] at he
  linarith

theorem outer_mass_combination (r : I → V → ℝ) (z a : I → ℝ) :
    mass (combination a r) + (∑ i, a i * z i) =
      ∑ i, a i * (mass (r i) + z i) := by
  rw [combination_mass]
  simp only [mul_add, sum_add_distrib]

/-- An exact finite coefficient certificate controls a whole real cone
of outer weights and every nonnegative twin weighting of arbitrary mass. -/
theorem completed_cell [Nonempty J] (G : SimpleGraph V) [DecidableRel G.Adj]
    (r : I → V → ℝ) (z κ : I → ℝ) (cuts twins : J → V → Bool) (mix : J → ℝ)
    (P : I → I → ℝ) (L : I → K → ℝ) (d : K → ℝ) (N : I → I → ℝ)
    (hm : ∀ j, 0 ≤ mix j) (hs : ∑ j, mix j = 1)
    (hc : ∀ i v, (∑ j, mix j * selectedProfile G (r i) (z i) (cuts j) v (twins j v)) ≤ κ i)
    (hp : ∀ i j, meanPair G cuts mix (r i) (r j) = 2 * P i j)
    (hcoeff : ∀ i j,
      ((mass (r i) + z i) * κ j + (mass (r j) + z j) * κ i) / 2 - P i j -
        25 * κ i * κ j / 4 = (∑ k, L i k * d k * L j k) + N i j)
    (hd : ∀ k, 0 ≤ d k) (hN : ∀ i j, 0 ≤ N i j)
    (a : I → ℝ) (ha : ∀ i, 0 ≤ a i) (b : V → ℝ) (hb : ∀ v, 0 ≤ b v) :
    ∃ j, 25 * completedCost G (combination a r) b (∑ i, a i * z i) (cuts j) ≤
      (mass (combination a r) + mass b + (∑ i, a i * z i)) ^ 2 := by
  have hgap : dualExcess (∑ j, mix j * cost G (combination a r) (cuts j))
      (∑ i, a i * κ i) (mass (combination a r) + (∑ i, a i * z i)) ≤ 0 := by
    change dualExcess (meanCost G cuts mix (combination a r)) _ _ ≤ 0
    rw [parent_mean_combination G r cuts mix P hp a, outer_mass_combination]
    exact cone_excess_nonpos P κ (fun i ↦ mass (r i) + z i) L d N hcoeff hd hN a ha
  obtain ⟨j, hj⟩ := completedCost_sharp_bound G (combination a r) b (∑ i, a i * z i)
    (mass (combination a r) + (∑ i, a i * z i)) cuts mix (∑ i, a i * κ i)
    hm hs (cell_column_bound G r z κ cuts twins mix hm hc a ha) hgap hb
  refine ⟨j, ?_⟩
  convert hj using 1
  congr 1
  simp only [mass]
  ring

end
end Erdos.P23.FreeMassConeKernel
