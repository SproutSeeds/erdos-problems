import P23SupportProjection
import P23WeightedCutMixture

/-! A real-parameter neighborhood theorem from finite cut-profile certificates. -/

set_option autoImplicit false

namespace Erdos.P23.SplitFamilyCertificate

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.CutPerturbation Erdos.P23.CutL1 Erdos.P23.SupportProjection
open Erdos.P23.WeightedCutMixture Erdos.P23.LocalPhaseArithmetic
noncomputable section
open scoped Classical

variable {V M : Type} [Fintype V] [Fintype M]

theorem phase_linear_bound (G : SimpleGraph V) (c : V → Bool) (b d : V → ℝ)
    (good : V → Bool) (group : V → Fin 5) (i : Fin 5)
    (hd : ∀ v, good v = false → 0 ≤ d v)
    (hg : ∀ v, good v = true → profile G b c v (c v) =
      if group v = i ∨ group v = next i then 1 else 0)
    (hb : ∀ v, good v = false → profile G b c v (c v) ≤ 2) :
    linearCost G b d c ≤ groupMass good group d i + groupMass good group d (next i) +
      2 * removedMass good d := by
  have hn : i ≠ next i := by fin_cases i <;> decide
  have ht (v : V) : d v * profile G b c v (c v) ≤
      (if group v = i then part good d v else 0) +
      (if group v = next i then part good d v else 0) + 2 * removed good d v := by
    cases hgv : good v
    · have h := mul_le_mul_of_nonneg_left (hb v hgv) (hd v hgv)
      simpa only [part, removed, hgv, Bool.not_false, Bool.false_eq_true,
        ↓reduceIte, ite_self, zero_add, mul_comm] using h
    · rw [hg v hgv]
      by_cases hi : group v = i <;> by_cases hj : group v = next i
      · exact False.elim (hn (hi.symm.trans hj))
      all_goals simp only [part, removed, hgv, Bool.not_true, Bool.false_eq_true,
        hi, hj, hn, Ne.symm hn, or_false, or_true, ↓reduceIte, mul_one, mul_zero,
        add_zero, zero_add, le_refl]
  have h := sum_le_sum (fun v (_ : v ∈ (univ : Finset V)) ↦ ht v)
  convert h using 1
  simp only [groupMass, pushWeight, removedMass, mass,
    sum_add_distrib, mul_sum]
  congr 2 <;> apply sum_congr rfl <;> intro v _ <;> split_ifs <;> rfl

theorem polar_linear_bound (p d : V → ℝ) (good : V → Bool) (target eta : ℝ)
    (hd : ∀ v, good v = false → 0 ≤ d v) (hm : mass d = 0)
    (hg : ∀ v, good v = true → p v = target)
    (hb : ∀ v, good v = false → p v ≤ target - eta) :
    (∑ v, d v * p v) ≤ -eta * removedMass good d := by
  have ht (v : V) : d v * p v ≤ target * d v - eta * removed good d v := by
    cases hgv : good v
    · have h := mul_le_mul_of_nonneg_left (hb v hgv) (hd v hgv)
      simp only [removed, part, hgv, Bool.not_false, ↓reduceIte]
      nlinarith
    · simp only [hg v hgv, removed, part, hgv, Bool.not_true,
        Bool.false_eq_true, ↓reduceIte, mul_zero, sub_zero, mul_comm, le_refl]
  calc
    _ ≤ ∑ v, (target * d v - eta * removed good d v) := sum_le_sum (fun v _ ↦ ht v)
    _ = _ := by
      simp only [sum_sub_distrib, ← mul_sum]
      change target * mass d - eta * removedMass good d = _
      rw [hm]
      ring

/-- Five cyclic cuts together with a strictly decreasing convex cut mean
control every signed perturbation in the stated L1 ball. -/
theorem perturbation_bound [Nonempty M] (G : SimpleGraph V)
    (phase : Fin 5 → V → Bool) (polar : M → V → Bool) (lam : M → ℝ)
    (good : V → Bool) (group : V → Fin 5) (rep : Fin 5 → V)
    (b d : V → ℝ) (m : ℝ)
    (hl : ∀ k, 0 ≤ lam k) (hs : ∑ k, lam k = 1)
    (hd : ∀ v, good v = false → 0 ≤ d v) (hmass : mass d = 0)
    (hm : 0 < m) (hm1 : m ≤ 1) (hsmall : l1 d ≤ m / 2000)
    (hbase : ∀ i, cost G b (phase i) ≤ 1)
    (hbaseP : meanCost G polar lam b ≤ 1)
    (hgood : ∀ i v, good v = true → profile G b (phase i) v (phase i v) =
      if group v = i ∨ group v = next i then 1 else 0)
    (hbad : ∀ i v, good v = false → profile G b (phase i) v (phase i v) ≤ 2)
    (hgoodP : ∀ v, good v = true → meanProfile G polar lam b v = 2 / 5)
    (hbadP : ∀ v, good v = false → meanProfile G polar lam b v ≤ 2 / 5 - m / 15)
    (hflat : ∀ i, cost G (flat good group rep d) (phase i) ≤ 0)
    (hflatP : meanCost G polar lam (flat good group rep d) ≤ 0) :
    (∃ i, cost G (fun v ↦ b v + d v) (phase i) ≤ 1) ∨
      ∃ k, cost G (fun v ↦ b v + d v) (polar k) ≤ 1 := by
  have hD : 0 ≤ removedMass good d := sum_nonneg (fun v _ ↦ removed_nonneg good d hd v)
  have hE : 0 ≤ errorSize good group d := add_nonneg hD (l1_nonneg _)
  have hu := mass_partition good group d
  have hphase (i : Fin 5) : cost G (fun v ↦ b v + d v) (phase i) ≤
      1 + groupMass good group d i + groupMass good group d (next i) +
        2 * removedMass good d + 2 * l1 d * errorSize good group d := by
    have hn := cost_near_flat G (phase i) d (flat good group rep d)
      (l1 d) (errorSize good group d) (l1_nonneg _) hE le_rfl
      (flat_norm good group rep d) (residual_norm good group rep d hd)
    have hv := phase_linear_bound G (phase i) b d good group i hd (hgood i) (hbad i)
    have he := cost_expansion G b d (phase i) 1
    simp only [one_mul, one_pow] at he
    rw [he]
    linarith [hbase i, hflat i]
  have hpolar : meanCost G polar lam (fun v ↦ b v + d v) ≤
      1 - (m / 15) * removedMass good d + 2 * l1 d * errorSize good group d := by
    have hn := mean_near_flat G polar lam d (flat good group rep d) hl hs
      (l1 d) (errorSize good group d) (l1_nonneg _) hE le_rfl
      (flat_norm good group rep d) (residual_norm good group rep d hd)
    have hv := polar_linear_bound (meanProfile G polar lam b) d good (2 / 5) (m / 15)
      hd hmass hgoodP hbadP
    rw [mean_expansion]
    linarith
  have h := Erdos.P23.SplitFamilyArithmetic.local_split_bound
    (fun i ↦ cost G (fun v ↦ b v + d v) (phase i)) (groupMass good group d)
    (meanCost G polar lam (fun v ↦ b v + d v)) (removedMass good d) (l1 d) m
    hD (l1_nonneg _) hm hm1 hsmall (by linarith)
    (by simpa only [errorSize, l1] using hphase)
    (by simpa only [errorSize, l1] using hpolar)
  rcases h with h | h
  · exact Or.inl h
  · obtain ⟨k, hk⟩ := exists_cost_le_mean G polar lam (fun v ↦ b v + d v) hl hs
    exact Or.inr ⟨k, hk.trans h⟩

end
end Erdos.P23.SplitFamilyCertificate
