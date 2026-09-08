import P23SplitFamilyArithmetic
import P23CutPerturbation

/-! Linear coefficient bounds on entire balanced split families. -/

set_option autoImplicit false

namespace Erdos.P23.ClassProfile

open Finset
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiTemplate
open Erdos.P23.SplitFamilyArithmetic
noncomputable section
open scoped Classical

variable {V I : Type} [Fintype V] [Fintype I]

def linearForm (C w : V → ℝ) : ℝ := ∑ u, w u * C u

def defectSum (s : V → Bool) (group : V → I) (C : V → ℝ) (A : I → ℝ) : ℝ :=
  ∑ u, if s u then A (group u) - C u else 0

theorem class_linear_sum (group : V → I) (w : V → ℝ) (A : I → ℝ) (t : ℝ)
    (hclass : ∀ i, pushWeight group w i = t) :
    linearForm (fun u ↦ A (group u)) w = t * mass A := by
  unfold linearForm
  rw [← pushWeight_sum group w A]
  simp only [hclass, mass, mul_sum]

theorem profile_le (s : V → Bool) (group : V → I) (w C : V → ℝ) (A : I → ℝ) (t : ℝ)
    (hw : ∀ u, 0 ≤ w u) (hs : ∀ u, s u = false → w u = 0)
    (hclass : ∀ i, pushWeight group w i = t)
    (hC : ∀ u, s u = true → C u ≤ A (group u)) :
    linearForm C w ≤ t * mass A := by
  rw [← class_linear_sum group w A t hclass]
  apply sum_le_sum
  intro u _
  cases hu : s u
  · simp only [hs u hu, zero_mul]
    exact le_rfl
  · exact mul_le_mul_of_nonneg_left (hC u hu) (hw u)

theorem profile_eq (s : V → Bool) (group : V → I) (w C : V → ℝ) (A : I → ℝ) (t : ℝ)
    (hs : ∀ u, s u = false → w u = 0) (hclass : ∀ i, pushWeight group w i = t)
    (hC : ∀ u, s u = true → C u = A (group u)) :
    linearForm C w = t * mass A := by
  rw [← class_linear_sum group w A t hclass]
  apply sum_congr rfl
  intro u _
  cases hu : s u
  · simp only [hs u hu, zero_mul]
  · rw [hC u hu]

theorem profile_defect (s : V → Bool) (group : V → I) (w C : V → ℝ) (A : I → ℝ) (m : ℝ)
    (hs : ∀ u, s u = false → w u = 0) (hclass : ∀ i, pushWeight group w i = 1)
    (hm : ∀ u, s u = true → m ≤ w u) (hC : ∀ u, s u = true → C u ≤ A (group u)) :
    linearForm C w ≤ mass A - m * defectSum s group C A := by
  have he : linearForm C w = mass A - ∑ u, w u * (A (group u) - C u) := by
    have h := class_linear_sum group w A 1 hclass
    simp only [one_mul] at h
    simp only [mul_sub, sum_sub_distrib]
    change linearForm C w = mass A - (linearForm (fun u ↦ A (group u)) w - linearForm C w)
    rw [h]
    ring
  have hb : m * defectSum s group C A ≤ ∑ u, w u * (A (group u) - C u) := by
    unfold defectSum
    rw [mul_sum]
    apply sum_le_sum
    intro u _
    cases hu : s u
    · simp only [Bool.false_eq_true, ↓reduceIte, hs u hu, mul_zero, zero_mul]
      exact le_rfl
    · simp only [↓reduceIte]
      exact mul_le_mul_of_nonneg_right (hm u hu) (sub_nonneg.mpr (hC u hu))
  linarith

theorem profile_margin (s : V → Bool) (group : V → I) (w C : V → ℝ) (A : I → ℝ)
    (m target eta : ℝ) (hm0 : 0 ≤ m) (hm1 : m ≤ 1)
    (hs : ∀ u, s u = false → w u = 0) (hclass : ∀ i, pushWeight group w i = 1)
    (hm : ∀ u, s u = true → m ≤ w u) (hC : ∀ u, s u = true → C u ≤ A (group u))
    (hA : mass A ≤ target) (hgap : eta ≤ target - mass A + defectSum s group C A) :
    linearForm C w ≤ target - m * eta := by
  exact profile_defect_bound _ _ _ _ _ _ hm0 hm1 hA hgap
    (profile_defect s group w C A m hs hclass hm hC)

end
end Erdos.P23.ClassProfile
