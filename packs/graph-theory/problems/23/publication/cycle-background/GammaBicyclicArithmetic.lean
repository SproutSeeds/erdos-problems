import Mathlib.Data.Int.Basic
import Mathlib.Tactic

/-!
# Arithmetic kernel for the P23 bicyclic Gamma frontier

This file formalizes both the cut-sufficient bicyclic closure and the stronger
scalar closure used for the odd-spindle case after the graph-theoretic
signature theorem in `../SPINDLE_SIGNATURE_THEOREM.md`.  It does not formalize
multiflow theory, graph minors, theta topology, or the seven-vertex structural
classification.
-/

namespace Erdos.P23.GammaBicyclic

theorem base_secant_pointwise (U d : ℤ) (hlower : 4 ≤ d) (hupper : d ≤ U) :
    (d + 1) ^ 2 ≤ (U + 6) * d + (1 - 4 * U) := by
  have hproduct : 0 ≤ (d - 4) * (U - d) :=
    mul_nonneg (by omega) (by omega)
  nlinarith

theorem base_secant_sum
    {ι : Type*} (s : Finset ι) (d : ι → ℤ) (U : ℤ)
    (hlower : ∀ i ∈ s, 4 ≤ d i)
    (hupper : ∀ i ∈ s, d i ≤ U) :
    ∑ i ∈ s, (d i + 1) ^ 2 ≤
      (U + 6) * (∑ i ∈ s, d i) + (s.card : ℤ) * (1 - 4 * U) := by
  calc
    ∑ i ∈ s, (d i + 1) ^ 2 ≤
        ∑ i ∈ s, ((U + 6) * d i + (1 - 4 * U)) := by
      exact Finset.sum_le_sum fun i hi ↦ base_secant_pointwise U (d i) (hlower i hi) (hupper i hi)
    _ = (U + 6) * (∑ i ∈ s, d i) + (s.card : ℤ) * (1 - 4 * U) := by
      rw [Finset.sum_add_distrib]
      simp [Finset.mul_sum]
      ring

theorem routed_many
    {ι : Type*} (s : Finset ι) (d : ι → ℤ) (N : ℤ)
    (hlower : ∀ i ∈ s, 4 ≤ d i)
    (hupper : ∀ i ∈ s, d i ≤ N - 3)
    (hsum : ∑ i ∈ s, d i ≤ N + 1)
    (hcard : 2 ≤ s.card)
    (hN : 8 ≤ N) :
    ∑ i ∈ s, (d i + 1) ^ 2 ≤ N ^ 2 := by
  have hsecant := base_secant_sum s d (N - 3) hlower hupper
  have hmultiplier : 0 ≤ N + 3 := by omega
  have hsumScaled : (N + 3) * (∑ i ∈ s, d i) ≤ (N + 3) * (N + 1) :=
    mul_le_mul_of_nonneg_left hsum hmultiplier
  have hcardInt : (2 : ℤ) ≤ (s.card : ℤ) := by exact_mod_cast hcard
  have hcoefficient : 13 - 4 * N ≤ 0 := by omega
  have hcardScaled : (s.card : ℤ) * (13 - 4 * N) ≤ 2 * (13 - 4 * N) :=
    mul_le_mul_of_nonpos_right hcardInt hcoefficient
  norm_num at hsecant
  nlinarith

theorem routed_single (d N : ℤ) (hdnonnegative : 0 ≤ d) (hupper : d ≤ N - 3) :
    (d + 1) ^ 2 ≤ N ^ 2 := by
  have hN : 0 ≤ N := by omega
  nlinarith

theorem spindle_selected_pointwise
    (U r d : ℤ) (hlower : r ≤ d) (hupper : d ≤ U) :
    (d + 1) ^ 2 ≤ (U + r + 2) * d + (1 - r * U) := by
  have hproduct : 0 ≤ (d - r) * (U - d) :=
    mul_nonneg (by omega) (by omega)
  nlinarith

theorem spindle_other_pointwise
    (U r d : ℤ) (hr : 4 ≤ r) (hlower : 4 ≤ d) (hupper : d ≤ U) :
    (d + 1) ^ 2 ≤ (U + r + 2) * d + (25 - 4 * (U + r + 2)) := by
  have hsecant := base_secant_pointwise U d hlower hupper
  have hslope : U + 6 ≤ U + r + 2 := by omega
  have hnonnegative : 0 ≤ d - 4 := by omega
  nlinarith

theorem spindle_scalar_closure
    (N r : ℤ) (hr : 4 ≤ r) (hvertices : 3 * r - 1 ≤ N) :
    N ^ 2 + r ^ 2 - 2 * r * N + 12 * r + 3 ≤ N ^ 2 := by
  have hproduct : 0 ≤ r * (N - (3 * r - 1)) :=
    mul_nonneg (by omega) (by omega)
  have hbase : 0 ≤ 5 * r ^ 2 - 14 * r - 3 := by
    nlinarith [sq_nonneg (r - 2)]
  nlinarith

theorem spindle_aggregate
    {ι κ : Type*}
    (selected : Finset ι) (other : Finset κ)
    (ds : ι → ℤ) (dother : κ → ℤ) (N r : ℤ)
    (hselectedCard : selected.card = 3)
    (hselectedLower : ∀ i ∈ selected, r ≤ ds i)
    (hselectedUpper : ∀ i ∈ selected, ds i ≤ N - 3)
    (hotherLower : ∀ i ∈ other, 4 ≤ dother i)
    (hotherUpper : ∀ i ∈ other, dother i ≤ N - 3)
    (hsum : (∑ i ∈ selected, ds i) + (∑ i ∈ other, dother i) ≤ N + 1)
    (hr : 4 ≤ r)
    (hvertices : 3 * r - 1 ≤ N) :
    (r + 1) ^ 2 +
        (∑ i ∈ selected, (ds i + 1) ^ 2) +
        (∑ i ∈ other, (dother i + 1) ^ 2) ≤ N ^ 2 := by
  let U := N - 3
  let A := U + r + 2
  have hselected :
      ∑ i ∈ selected, (ds i + 1) ^ 2 ≤
        A * (∑ i ∈ selected, ds i) + (selected.card : ℤ) * (1 - r * U) := by
    calc
      ∑ i ∈ selected, (ds i + 1) ^ 2 ≤
          ∑ i ∈ selected, (A * ds i + (1 - r * U)) := by
        exact Finset.sum_le_sum fun i hi ↦
          spindle_selected_pointwise U r (ds i) (hselectedLower i hi) (hselectedUpper i hi)
      _ = A * (∑ i ∈ selected, ds i) + (selected.card : ℤ) * (1 - r * U) := by
        rw [Finset.sum_add_distrib]
        simp [Finset.mul_sum]
        ring
  have hother :
      ∑ i ∈ other, (dother i + 1) ^ 2 ≤
        A * (∑ i ∈ other, dother i) + (other.card : ℤ) * (25 - 4 * A) := by
    calc
      ∑ i ∈ other, (dother i + 1) ^ 2 ≤
          ∑ i ∈ other, (A * dother i + (25 - 4 * A)) := by
        exact Finset.sum_le_sum fun i hi ↦
          spindle_other_pointwise U r (dother i) hr (hotherLower i hi) (hotherUpper i hi)
      _ = A * (∑ i ∈ other, dother i) + (other.card : ℤ) * (25 - 4 * A) := by
        rw [Finset.sum_add_distrib]
        simp [Finset.mul_sum]
        ring
  have hA : 0 ≤ A := by dsimp [A, U]; omega
  have hsumScaled :
      A * ((∑ i ∈ selected, ds i) + (∑ i ∈ other, dother i)) ≤ A * (N + 1) :=
    mul_le_mul_of_nonneg_left hsum hA
  have hotherCoefficient : 25 - 4 * A ≤ 0 := by dsimp [A, U]; omega
  have hotherTerm : (other.card : ℤ) * (25 - 4 * A) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos (by positivity) hotherCoefficient
  have hscalar := spindle_scalar_closure N r hr hvertices
  have hselectedCardInt : (selected.card : ℤ) = 3 := by exact_mod_cast hselectedCard
  dsimp [A, U] at hselected hother hsumScaled hotherCoefficient hscalar ⊢
  nlinarith

end Erdos.P23.GammaBicyclic
