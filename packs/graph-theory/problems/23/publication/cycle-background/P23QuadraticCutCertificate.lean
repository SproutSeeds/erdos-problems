import P23CycleDefectArithmetic

/-! A finite coefficient certificate for five cuts with missing-edge savings. -/

set_option autoImplicit false

namespace Erdos.P23.QuadraticCutCertificate

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut
open Erdos.P23.CycleDefectArithmetic
noncomputable section
open scoped Classical

variable {V : Type} [Fintype V]

def form (M : V → V → ℕ) (w : V → ℝ) : ℝ :=
  ∑ u, ∑ v, (M u v : ℝ) * w u * w v

theorem form_mono (M N : V → V → ℕ) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v)
    (h : ∀ u v, M u v ≤ N u v) : form M w ≤ form N w := by
  apply sum_le_sum
  intro u _
  apply sum_le_sum
  intro v _
  exact mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (h u v)) (hw u)) (hw v)

theorem form_add (M N : V → V → ℕ) (w : V → ℝ) :
    form (fun u v ↦ M u v + N u v) w = form M w + form N w := by
  simp only [form, Nat.cast_add, add_mul, sum_add_distrib]

theorem form_swap (M : V → V → ℕ) (w : V → ℝ) :
    form (fun u v ↦ M v u) w = form M w := by
  unfold form
  rw [sum_comm]
  apply sum_congr rfl
  intro u _
  apply sum_congr rfl
  intro v _
  ring

def predicateMass (p : V → Prop) [DecidablePred p] (w : V → ℝ) : ℝ :=
  ∑ v, if p v then w v else 0

def rectangle (p q : V → Prop) [DecidablePred p] [DecidablePred q] (u v : V) : ℕ :=
  if p u ∧ q v then 1 else 0

theorem form_rectangle (p q : V → Prop) [DecidablePred p] [DecidablePred q] (w : V → ℝ) :
    form (rectangle p q) w = predicateMass p w * predicateMass q w := by
  have ht (u v : V) : (rectangle p q u v : ℝ) * w u * w v =
      (if p u then w u else 0) * (if q v then w v else 0) := by
    by_cases hp : p u <;> by_cases hq : q v <;> simp [rectangle, hp, hq]
  simp only [form, ht, predicateMass, ← mul_sum, ← sum_mul]

def monoCoeff (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (u v : V) : ℕ :=
  if G.Adj u v ∧ c u = c v then 1 else 0

theorem form_monoCoeff (G : SimpleGraph V) [DecidableRel G.Adj] (c : V → Bool) (w : V → ℝ) :
    form (monoCoeff G c) w = 2 * cost G w c := by
  have he : form (monoCoeff G c) w = orderedMono G w c := by
    apply sum_congr rfl
    intro u _
    apply sum_congr rfl
    intro v _
    by_cases ha : G.Adj u v <;> by_cases hc : c u = c v <;>
      simp [monoCoeff, monoTerm, edgeTerm, ha, hc]
  rw [he]
  unfold cost
  ring

def lossCoeff [DecidableEq V] (row : V → Option (Fin 5)) (target : V → V) (i : Fin 5) (u v : V) : ℕ :=
  if row u = some i ∧ target u = v then 1 else 0

def lossMass (row : V → Option (Fin 5)) (target : V → V) (w : V → ℝ) (i : Fin 5) : ℝ :=
  ∑ v, if row v = some i then w v * w (target v) else 0

theorem form_lossCoeff [DecidableEq V] (row : V → Option (Fin 5)) (target : V → V)
    (w : V → ℝ) (i : Fin 5) : form (lossCoeff row target i) w = lossMass row target w i := by
  unfold form lossMass
  apply sum_congr rfl
  intro u _
  by_cases hr : row u = some i
  · simp [lossCoeff, hr, ite_mul]
  · simp [lossCoeff, hr]

def classMass (label : V → Option (Fin 5)) (w : V → ℝ) (i : Fin 5) : ℝ :=
  predicateMass (fun v ↦ label v = some i) w

def removedMass (label : V → Option (Fin 5)) (w : V → ℝ) : ℝ :=
  predicateMass (fun v ↦ label v = none) w

def extraMass (row : V → Option (Fin 5)) (w : V → ℝ) : ℝ :=
  predicateMass (fun v ↦ row v ≠ none) w

def bad (label row : V → Option (Fin 5)) (v : V) : Prop := label v = none ∨ row v ≠ none

instance bad_decidable (label row : V → Option (Fin 5)) : DecidablePred (bad label row) :=
  fun v ↦ inferInstanceAs (Decidable (label v = none ∨ row v ≠ none))

def classCoeff (label : V → Option (Fin 5)) (i : Fin 5) : V → V → ℕ :=
  rectangle (fun v ↦ label v = some i) (fun v ↦ label v = some (Fin.ofNat 5 (i.val + 1)))

def errorCoeff (label row : V → Option (Fin 5)) (off : V → Prop) [DecidablePred off] : V → V → ℕ :=
  rectangle (bad label row) off

def Certificate [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (cuts : Fin 5 → V → Bool)
    (label row : V → Option (Fin 5)) (target : V → V) (off : V → Prop) [DecidablePred off] : Prop :=
  (∀ v, row v ≠ none → label v ≠ none) ∧
  ∀ i u v, monoCoeff G (cuts i) u v + lossCoeff row target i u v + lossCoeff row target i v u ≤
    classCoeff label i u v + classCoeff label i v u +
      errorCoeff label row off u v + errorCoeff label row off v u

theorem bad_mass_partition (label row : V → Option (Fin 5)) (w : V → ℝ)
    (h : ∀ v, row v ≠ none → label v ≠ none) :
    predicateMass (bad label row) w = extraMass row w + removedMass label w := by
  simp only [extraMass, removedMass, predicateMass]
  rw [← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  by_cases hr : row v = none <;> by_cases hl : label v = none <;> simp_all [bad]

theorem certified_product_bound [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (cuts : Fin 5 → V → Bool)
    (label row : V → Option (Fin 5)) (target : V → V) (off : V → Prop) [DecidablePred off]
    (hc : Certificate G cuts label row target off) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v) (i : Fin 5) :
    cost G w (cuts i) ≤ classMass label w i * classMass label w (Fin.ofNat 5 (i.val + 1)) -
      lossMass row target w i + (extraMass row w + removedMass label w) * predicateMass off w := by
  have h := form_mono _ _ w hw (hc.2 i)
  simp only [form_add, form_swap, form_monoCoeff, form_lossCoeff,
    classCoeff, errorCoeff, form_rectangle] at h
  rw [bad_mass_partition label row w hc.1] at h
  change 2 * cost G w (cuts i) + lossMass row target w i + lossMass row target w i ≤
    classMass label w i * classMass label w (Fin.ofNat 5 (i.val + 1)) +
    classMass label w i * classMass label w (Fin.ofNat 5 (i.val + 1)) +
    (extraMass row w + removedMass label w) * predicateMass off w +
    (extraMass row w + removedMass label w) * predicateMass off w at h
  linarith

theorem predicateMass_nonneg (p : V → Prop) [DecidablePred p] (w : V → ℝ) (hw : ∀ v, 0 ≤ w v) :
    0 ≤ predicateMass p w := by
  apply sum_nonneg
  intro v _
  split_ifs <;> first | exact hw v | exact le_rfl

theorem class_mass_partition (label : V → Option (Fin 5)) (w : V → ℝ) :
    mass (classMass label w) + removedMass label w = mass w := by
  simp only [mass, classMass, removedMass, predicateMass]
  rw [sum_comm, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  by_cases hl : label v = none
  · simp [hl]
  · obtain ⟨i, hi⟩ := Option.ne_none_iff_exists'.mp hl
    simp [hi]

theorem loss_mass_sum (row : V → Option (Fin 5)) (target : V → V) (w : V → ℝ) :
    mass (lossMass row target w) = ∑ v, if row v ≠ none then w v * w (target v) else 0 := by
  unfold mass lossMass
  rw [sum_comm]
  apply sum_congr rfl
  intro v _
  cases row v <;> simp

theorem loss_mass_lower_bound (row : V → Option (Fin 5)) (target : V → V)
    (w : V → ℝ) (hw : ∀ v, 0 ≤ w v) (m : ℝ)
    (ht : ∀ v, row v ≠ none → m ≤ w (target v)) :
    m * extraMass row w ≤ mass (lossMass row target w) := by
  rw [loss_mass_sum]
  unfold extraMass predicateMass
  rw [mul_sum]
  apply sum_le_sum
  intro v _
  dsimp only
  by_cases hr : row v = none
  · simp [hr]
  · rw [if_pos hr, if_pos hr]
    nlinarith [mul_le_mul_of_nonneg_left (ht v hr) (hw v)]

theorem certified_cut_tube [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (cuts : Fin 5 → V → Bool)
    (label row : V → Option (Fin 5)) (target : V → V) (off : V → Prop) [DecidablePred off]
    (hc : Certificate G cuts label row target off) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v)
    (hmass : mass w = 1) (hr : predicateMass off w ≤ (1 : ℝ) / 175)
    (ht : ∀ v, row v ≠ none → (1 : ℝ) / 10 ≤ w (target v)) :
    ∃ i, 25 * cost G w (cuts i) ≤ 1 := by
  have hx (i) : 0 ≤ classMass label w i := predicateMass_nonneg _ w hw
  have hL (i) : 0 ≤ lossMass row target w i := by
    apply sum_nonneg
    intro v _
    split_ifs <;> first | exact mul_nonneg (hw v) (hw _) | exact le_rfl
  have hp := class_mass_partition label w
  rw [hmass] at hp
  have hl := loss_mass_lower_bound row target w hw ((1 : ℝ) / 10) ht
  apply five_cycle_defect_tube (fun i ↦ cost G w (cuts i)) (classMass label w)
    (lossMass row target w) (removedMass label w) (extraMass row w) (predicateMass off w)
    hx hL (predicateMass_nonneg _ w hw) (predicateMass_nonneg _ w hw)
    (predicateMass_nonneg _ w hw) hr (by linarith) (by linarith)
  exact certified_product_bound G cuts label row target off hc w hw

end
end Erdos.P23.QuadraticCutCertificate
