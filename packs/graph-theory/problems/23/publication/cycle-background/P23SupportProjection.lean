import P23CutL1

/-! Signed projection onto directions with zero class totals. -/

set_option autoImplicit false

namespace Erdos.P23.SupportProjection

open Finset
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiTemplate
open Erdos.P23.CutPerturbation Erdos.P23.CutL1
noncomputable section
open scoped Classical

variable {V I J : Type} [Fintype V] [Fintype I] [Fintype J]

def groupMass (good : V → Bool) (group : V → I) (d : V → ℝ) : I → ℝ :=
  pushWeight group (part good d)
def removed (good : V → Bool) (d : V → ℝ) : V → ℝ := part (fun v ↦ !(good v)) d
def removedMass (good : V → Bool) (d : V → ℝ) : ℝ := mass (removed good d)
def flat (good : V → Bool) (group : V → I) (rep : I → V) (d : V → ℝ) (v : V) : ℝ :=
  part good d v - pushWeight rep (groupMass good group d) v
def errorSize (good : V → Bool) (group : V → I) (d : V → ℝ) : ℝ :=
  removedMass good d + l1 (groupMass good group d)

theorem mass_partition (good : V → Bool) (group : V → I) (d : V → ℝ) :
    mass (groupMass good group d) + removedMass good d = mass d := by
  rw [groupMass, pushWeight_mass]
  exact part_mass_partition good d

omit [Fintype V] in
theorem removed_nonneg (good : V → Bool) (d : V → ℝ)
    (hd : ∀ v, good v = false → 0 ≤ d v) : ∀ v, 0 ≤ removed good d v := by
  intro v
  cases hg : good v
  · simpa only [removed, part, hg, Bool.not_false, ↓reduceIte] using hd v hg
  · simp only [removed, part, hg, Bool.not_true, Bool.false_eq_true, ↓reduceIte, le_refl]

theorem residual_identity (good : V → Bool) (group : V → I) (rep : I → V) (d : V → ℝ) :
    (fun v ↦ d v - flat good group rep d v) =
      fun v ↦ removed good d v + pushWeight rep (groupMass good group d) v := by
  funext v
  cases hg : good v <;> simp [flat, removed, part, hg]

theorem flat_norm (good : V → Bool) (group : V → I) (rep : I → V) (d : V → ℝ) :
    l1 (flat good group rep d) ≤ 2 * l1 d := by
  have hg : l1 (groupMass good group d) ≤ l1 d :=
    (l1_pushWeight_le group (part good d)).trans (l1_part_le good d)
  have h := l1_sub (part good d) (pushWeight rep (groupMass good group d))
  change l1 (flat good group rep d) ≤ _ at h
  linarith [l1_part_le good d, l1_pushWeight_le rep (groupMass good group d)]

theorem residual_norm (good : V → Bool) (group : V → I) (rep : I → V) (d : V → ℝ)
    (hd : ∀ v, good v = false → 0 ≤ d v) :
    l1 (fun v ↦ d v - flat good group rep d v) ≤ errorSize good group d := by
  rw [residual_identity]
  have h := l1_add (removed good d) (pushWeight rep (groupMass good group d))
  rw [l1_of_nonneg (removed good d) (removed_nonneg good d hd)] at h
  exact h.trans (add_le_add le_rfl (l1_pushWeight_le rep (groupMass good group d)))

theorem retraction (good : V → Bool) (group : V → I) (rep : I → V) (d : V → ℝ) (v : V) :
    pushWeight rep (groupMass good group d) v =
      ∑ u, if rep (group u) = v then part good d u else 0 := by
  have h := pushWeight_sum group (part good d) (fun i ↦ if rep i = v then 1 else 0)
  simpa only [groupMass, pushWeight, mul_ite, mul_one, mul_zero] using h

def projectionCoeff [DecidableEq V] (good : V → Bool) (group : V → I) (rep : I → V) (u v : V) : ℤ :=
  if good u then (if u = v then 1 else 0) - (if rep (group u) = v then 1 else 0) else 0

theorem flat_matrix [DecidableEq V] (good : V → Bool) (group : V → I) (rep : I → V) (d : V → ℝ) (v : V) :
    flat good group rep d v = ∑ u, d u * (projectionCoeff good group rep u v : ℝ) := by
  have ht (u : V) : d u * (projectionCoeff good group rep u v : ℝ) =
      (if u = v then part good d u else 0) -
        (if rep (group u) = v then part good d u else 0) := by
    cases hg : good u <;> by_cases hu : u = v <;> by_cases hr : rep (group u) = v <;>
      simp_all [projectionCoeff, part]
  simp only [ht, sum_sub_distrib, sum_ite_eq', mem_univ, ↓reduceIte]
  unfold flat
  rw [retraction good group rep d v]
  congr 1
  apply sum_congr rfl
  intro u _
  split_ifs <;> rfl

theorem flat_combination [DecidableEq V] (good : V → Bool) (group : V → I) (rep : I → V)
    (extra : J → V) (ray : J → V → ℤ)
    (hc : ∀ u v, projectionCoeff good group rep u v = ∑ j, if extra j = u then ray j v else 0)
    (d : V → ℝ) :
    flat good group rep d = combination (fun j ↦ d (extra j)) (fun j v ↦ (ray j v : ℝ)) := by
  funext v
  rw [flat_matrix]
  simp only [hc, Int.cast_sum, Int.cast_ite, Int.cast_zero, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  simp only [mul_ite, mul_zero, sum_ite_eq, mem_univ, ↓reduceIte]

end
end Erdos.P23.SupportProjection
