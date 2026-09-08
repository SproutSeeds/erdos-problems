import P23ClebschMenuTransport
import Mathlib.Data.Fin.Tuple.Sort

/-! A global symmetry reduction for the 43-menu problem, including ties and zero weights. -/

set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000
set_option synthInstance.maxSize 1000

namespace Erdos.P23.MycielskiNormalForm

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
open Erdos.P23.ClebschTransport Erdos.P23.ClebschMenuTransport

def generator : Fin 5 → Fin 16 := ![1, 2, 4, 8, 15]

def inverseStabilizer : Fin 24 → Fin 24 :=
  ![0, 1, 2, 4, 3, 5, 6, 7, 12, 18, 13, 19, 8, 10, 14, 20, 16, 22, 9, 11, 15, 21, 17, 23]

theorem stabilizer_inverse : ∀ k v,
    stabilizer (inverseStabilizer k) (stabilizer k v) = v ∧
    stabilizer k (stabilizer (inverseStabilizer k) v) = v := by decide

theorem axisSwap_inverse : ∀ i v, axisSwap i (axisSwap i v) = v := by decide

theorem translate_inverse : ∀ r v, translate r (translate r v) = v := by decide

theorem axisSwap_zero : ∀ i, axisSwap i 0 = 0 := by decide

theorem translate_zero : ∀ r, translate r 0 = r := by decide

def symmetry (r : Fin 16) (i : Fin 5) (k : Fin 24) : Equiv.Perm (Fin 16) where
  toFun v := translate r (axisSwap i (stabilizer k v))
  invFun v := stabilizer (inverseStabilizer k) (axisSwap i (translate r v))
  left_inv v := by
    dsimp only
    rw [translate_inverse, axisSwap_inverse, (stabilizer_inverse k v).1]
  right_inv v := by
    dsimp only
    rw [(stabilizer_inverse k _).2, axisSwap_inverse, translate_inverse]

theorem symmetry_graph (r : Fin 16) (i : Fin 5) (k : Fin 24) (u v : Fin 16) :
    clebsch.Adj (symmetry r i k u) (symmetry r i k v) ↔ clebsch.Adj u v :=
  (translate_graph _ _ _).trans ((axisSwap_graph _ _ _).trans (stabilizer_graph _ _ _))

theorem symmetry_zero (r : Fin 16) (i : Fin 5) (k : Fin 24) : symmetry r i k 0 = r := by
  change translate r (axisSwap i (stabilizer k 0)) = r
  rw [(stabilizer_roots k).1, axisSwap_zero, translate_zero]

theorem symmetry_menu (r : Fin 16) (i : Fin 5) (k : Fin 24)
    (c : Fin 16 → Bool) (hc : AdaptiveMenu c) : AdaptiveMenu (c ∘ symmetry r i k) :=
  stabilizer_menu k _ (axisSwap_menu i _ (translate_menu r c hc))

theorem symmetry_inverse_menu (r : Fin 16) (i : Fin 5) (k : Fin 24)
    (c : Fin 16 → Bool) (hc : AdaptiveMenu c) : AdaptiveMenu (c ∘ (symmetry r i k).symm) :=
  translate_menu r _ (axisSwap_menu i _ (stabilizer_menu (inverseStabilizer k) c hc))

theorem neighbor_patterns : ∀ a b c d e : Fin 5,
    a ≠ b → a ≠ c → a ≠ d → a ≠ e → b ≠ c → b ≠ d → b ≠ e → c ≠ d → c ≠ e → d ≠ e →
    ∃ i k, ∀ j, axisSwap i (stabilizer k (generator j)) = generator (![a, b, c, d, e] j) := by
  decide

theorem neighbor_permutations (p : Fin 5 → Fin 5) (hp : Function.Injective p) :
    ∃ i k, ∀ j, axisSwap i (stabilizer k (generator j)) = generator (p j) := by
  obtain ⟨i, k, hik⟩ := neighbor_patterns (p 0) (p 1) (p 2) (p 3) (p 4)
    (hp.ne (by decide)) (hp.ne (by decide)) (hp.ne (by decide)) (hp.ne (by decide))
    (hp.ne (by decide)) (hp.ne (by decide)) (hp.ne (by decide))
    (hp.ne (by decide)) (hp.ne (by decide)) (hp.ne (by decide))
  refine ⟨i, k, ?_⟩
  intro j
  fin_cases j <;> simpa only [Matrix.cons_val_zero, Matrix.cons_val_succ, Matrix.head_cons] using hik _

noncomputable section
open scoped Classical

def NormalOriginal (a : Fin 16 → ℝ) : Prop :=
  (∀ v, a v ≤ a 0) ∧ Antitone (a ∘ generator)

theorem exists_normal_original (a : Fin 16 → ℝ) :
    ∃ r i k, NormalOriginal (a ∘ symmetry r i k) := by
  obtain ⟨r, _, hr⟩ := Finset.exists_max_image Finset.univ a Finset.univ_nonempty
  let p := Tuple.sort (fun j ↦ -a (translate r (generator j)))
  obtain ⟨i, k, hik⟩ := neighbor_permutations p p.injective
  refine ⟨r, i, k, ?_, ?_⟩
  · intro v
    simpa only [Function.comp_apply, symmetry_zero] using hr (symmetry r i k v) (mem_univ _)
  · intro u v huv
    have hp := Tuple.monotone_sort (fun j ↦ -a (translate r (generator j))) huv
    change a (translate r (axisSwap i (stabilizer k (generator v)))) ≤
      a (translate r (axisSwap i (stabilizer k (generator u))))
    rw [hik, hik]
    exact neg_le_neg_iff.mp hp

theorem mass_comp (e : Equiv.Perm (Fin 16)) (a : Fin 16 → ℝ) : mass (a ∘ e) = mass a :=
  Equiv.sum_comp e a

theorem cost_comp (e : Equiv.Perm (Fin 16))
    (hg : ∀ u v, clebsch.Adj (e u) (e v) ↔ clebsch.Adj u v)
    (a : Fin 16 → ℝ) (c : Fin 16 → Bool) :
    cost clebsch (a ∘ e) (c ∘ e) = cost clebsch a c := by
  unfold cost orderedMono
  congr 1
  apply Fintype.sum_equiv e
  intro u
  apply Fintype.sum_equiv e
  intro v
  simp only [monoTerm, edgeTerm, Function.comp_apply, hg]

theorem profile_comp (e : Equiv.Perm (Fin 16))
    (hg : ∀ u v, clebsch.Adj (e u) (e v) ↔ clebsch.Adj u v)
    (a : Fin 16 → ℝ) (c : Fin 16 → Bool) (v : Fin 16) (q : Bool) :
    profile clebsch (a ∘ e) (c ∘ e) v q = profile clebsch a c (e v) q := by
  unfold profile
  apply Fintype.sum_equiv e
  intro u
  simp only [Function.comp_apply, hg]

theorem completedCost_comp (e : Equiv.Perm (Fin 16))
    (hg : ∀ u v, clebsch.Adj (e u) (e v) ↔ clebsch.Adj u v)
    (a b : Fin 16 → ℝ) (z : ℝ) (c : Fin 16 → Bool) :
    completedCost clebsch (a ∘ e) (b ∘ e) z (c ∘ e) = completedCost clebsch a b z c := by
  unfold completedCost
  rw [cost_comp e hg]
  congr 1
  apply Fintype.sum_equiv e
  intro v
  simp only [profile_comp e hg, Function.comp_apply]

def MenuBound (a b : Fin 16 → ℝ) (z : ℝ) : Prop :=
  ∃ c, AdaptiveMenu c ∧
    25 * completedCost clebsch a b z c ≤ (mass a + mass b + z) ^ 2

theorem menuBound_symmetry_iff (r : Fin 16) (i : Fin 5) (k : Fin 24)
    (a b : Fin 16 → ℝ) (z : ℝ) :
    MenuBound (a ∘ symmetry r i k) (b ∘ symmetry r i k) z ↔ MenuBound a b z := by
  constructor
  · rintro ⟨c, hm, hc⟩
    refine ⟨c ∘ (symmetry r i k).symm, symmetry_inverse_menu r i k c hm, ?_⟩
    have he := completedCost_comp (symmetry r i k) (symmetry_graph r i k)
      a b z (c ∘ (symmetry r i k).symm)
    have hcomp : (c ∘ (symmetry r i k).symm) ∘ symmetry r i k = c := by funext v; simp
    rw [hcomp] at he
    simpa only [he, mass_comp] using hc
  · rintro ⟨c, hm, hc⟩
    refine ⟨c ∘ symmetry r i k, symmetry_menu r i k c hm, ?_⟩
    simpa only [completedCost_comp _ (symmetry_graph r i k), mass_comp] using hc

theorem normal_original_suffices
    (h : ∀ a b z, (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z →
      NormalOriginal a → MenuBound a b z)
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) : MenuBound a b z := by
  obtain ⟨r, i, k, hn⟩ := exists_normal_original a
  exact (menuBound_symmetry_iff r i k a b z).mp
    (h _ _ z (fun v ↦ ha _) (fun v ↦ hb _) hz hn)

theorem profile_scale (a : Fin 16 → ℝ) (c : Fin 16 → Bool) (r : ℝ) (v : Fin 16) (q : Bool) :
    profile clebsch (fun u ↦ r * a u) c v q = r * profile clebsch a c v q := by
  simp only [profile, mul_sum]
  apply sum_congr rfl
  intro u _
  split_ifs <;> simp

theorem completedCost_scale (a b : Fin 16 → ℝ) (z r : ℝ) (hr : 0 ≤ r) (c : Fin 16 → Bool) :
    completedCost clebsch (fun v ↦ r * a v) (fun v ↦ r * b v) (r * z) c =
      r ^ 2 * completedCost clebsch a b z c := by
  have ht (v : Fin 16) : r * b v *
      min (r * z + r * profile clebsch a c v false) (r * profile clebsch a c v true) =
      r ^ 2 * (b v * min (z + profile clebsch a c v false) (profile clebsch a c v true)) := by
    rw [← mul_add, ← mul_min_of_nonneg _ _ hr]
    ring
  simp only [completedCost, cost_scale, profile_scale, ht, ← mul_sum, mul_add]

theorem menuBound_scale_iff (a b : Fin 16 → ℝ) (z r : ℝ) (hr : 0 < r) :
    MenuBound (fun v ↦ r * a v) (fun v ↦ r * b v) (r * z) ↔ MenuBound a b z := by
  have hcost (c : Fin 16 → Bool) := completedCost_scale a b z r hr.le c
  have hmass : mass (fun v ↦ r * a v) + mass (fun v ↦ r * b v) + r * z =
      r * (mass a + mass b + z) := by rw [mass_scale, mass_scale]; ring
  have hi (c : Fin 16 → Bool) :
      25 * completedCost clebsch (fun v ↦ r * a v) (fun v ↦ r * b v) (r * z) c ≤
        (mass (fun v ↦ r * a v) + mass (fun v ↦ r * b v) + r * z) ^ 2 ↔
      25 * completedCost clebsch a b z c ≤ (mass a + mass b + z) ^ 2 := by
    rw [hcost, hmass, mul_pow, ← mul_assoc, mul_comm 25 (r ^ 2), mul_assoc]
    exact mul_le_mul_iff_right₀ (sq_pos_of_pos hr)
  simp only [MenuBound, hi]

theorem unit_normal_original_suffices
    (h : ∀ a b z, (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z →
      mass a + mass b + z = 1 → NormalOriginal a → MenuBound a b z)
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) : MenuBound a b z := by
  apply normal_original_suffices _ a b z ha hb hz
  intro a b z ha hb hz hn
  let S := mass a + mass b + z
  have hA : 0 ≤ mass a := sum_nonneg (fun v _ ↦ ha v)
  have hB : 0 ≤ mass b := sum_nonneg (fun v _ ↦ hb v)
  by_cases hS : 0 < S
  · let r := S⁻¹
    have hr : 0 < r := inv_pos.mpr hS
    apply (menuBound_scale_iff a b z r hr).mp
    apply h _ _ _ (fun v ↦ mul_nonneg hr.le (ha v))
      (fun v ↦ mul_nonneg hr.le (hb v)) (mul_nonneg hr.le hz)
    · rw [mass_scale, mass_scale]
      change S⁻¹ * mass a + S⁻¹ * mass b + S⁻¹ * z = 1
      rw [← mul_add, ← mul_add]
      exact inv_mul_cancel₀ hS.ne'
    · exact ⟨fun v ↦ mul_le_mul_of_nonneg_left (hn.1 v) hr.le,
        fun u v huv ↦ mul_le_mul_of_nonneg_left (hn.2 huv) hr.le⟩
  · have hsmall : 5 * mass a ≤ 2 * (mass a + mass b + z) := by dsimp [S] at hS; linarith
    exact clebsch_boundary_menu a b z ha hb hz (Or.inr (Or.inr hsmall))

end
end Erdos.P23.MycielskiNormalForm
