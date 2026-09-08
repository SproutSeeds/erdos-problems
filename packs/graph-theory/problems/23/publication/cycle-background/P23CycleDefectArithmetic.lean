import P23CutPerturbation

set_option autoImplicit false

namespace Erdos.P23.CycleDefectArithmetic

open Finset
open Erdos.P23.WeightedNeighborhood

theorem perturbed_pair_sum (a b L E : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a + b ≤ 1)
    (hL : 0 ≤ L) (hE : 0 ≤ E)
    (hp : (1 : ℝ) / 25 + L - E < a * b) :
    (2 : ℝ) / 5 + (20 : ℝ) / 7 * L - 10 * E < a + b := by
  have hpos : 0 < a + b + (2 : ℝ) / 5 := by linarith
  have hsq : 4 * (L - E) < (a + b - (2 : ℝ) / 5) * (a + b + (2 : ℝ) / 5) := by
    nlinarith [sq_nonneg (a - b)]
  have hterm : (a + b + (2 : ℝ) / 5) * ((20 : ℝ) / 7 * L - 10 * E) ≤ 4 * (L - E) := by
    nlinarith [mul_nonneg hL (sub_nonneg.mpr hab), mul_nonneg hE (add_nonneg ha hb)]
  by_contra hn
  have hdelta : a + b - (2 : ℝ) / 5 ≤ (20 : ℝ) / 7 * L - 10 * E := by linarith
  have hm := mul_le_mul_of_nonneg_left hdelta hpos.le
  nlinarith

theorem five_cycle_defect_budget (q x L : Fin 5 → ℝ) (d E : ℝ)
    (hx : ∀ i, 0 ≤ x i) (hL : ∀ i, 0 ≤ L i) (hd : 0 ≤ d) (hE : 0 ≤ E)
    (hmass : mass x = 1 - d)
    (hq : ∀ i, q i ≤ x i * x (Fin.ofNat 5 (i.val + 1)) - L i + E)
    (hbudget : 50 * E ≤ 2 * d + (20 : ℝ) / 7 * mass L) :
    ∃ i, 25 * q i ≤ 1 := by
  by_contra hn
  push_neg at hn
  have hsum : x 0 + x 1 + x 2 + x 3 + x 4 = 1 - d := by
    simpa [mass, Fin.sum_univ_succ, add_assoc] using hmass
  have hp (i : Fin 5) : x i + x (Fin.ofNat 5 (i.val + 1)) ≤ 1 := by
    fin_cases i
    · change x 0 + x 1 ≤ 1
      linarith [hx 2, hx 3, hx 4]
    · change x 1 + x 2 ≤ 1
      linarith [hx 0, hx 3, hx 4]
    · change x 2 + x 3 ≤ 1
      linarith [hx 0, hx 1, hx 4]
    · change x 3 + x 4 ≤ 1
      linarith [hx 0, hx 1, hx 2]
    · change x 4 + x 0 ≤ 1
      linarith [hx 1, hx 2, hx 3]
  have hs (i : Fin 5) : (2 : ℝ) / 5 + (20 : ℝ) / 7 * L i - 10 * E <
      x i + x (Fin.ofNat 5 (i.val + 1)) :=
    perturbed_pair_sum _ _ _ _ (hx i) (hx _) (hp i) (hL i) hE (by linarith [hn i, hq i])
  have h0 := hs 0
  have h1 := hs 1
  have h2 := hs 2
  have h3 := hs 3
  have h4 := hs 4
  change (2 : ℝ) / 5 + (20 : ℝ) / 7 * L 0 - 10 * E < x 0 + x 1 at h0
  change (2 : ℝ) / 5 + (20 : ℝ) / 7 * L 1 - 10 * E < x 1 + x 2 at h1
  change (2 : ℝ) / 5 + (20 : ℝ) / 7 * L 2 - 10 * E < x 2 + x 3 at h2
  change (2 : ℝ) / 5 + (20 : ℝ) / 7 * L 3 - 10 * E < x 3 + x 4 at h3
  change (2 : ℝ) / 5 + (20 : ℝ) / 7 * L 4 - 10 * E < x 4 + x 0 at h4
  simp [mass, Fin.sum_univ_succ] at hbudget
  linarith

theorem five_cycle_defect_tube (q x L : Fin 5 → ℝ) (d p R : ℝ)
    (hx : ∀ i, 0 ≤ x i) (hL : ∀ i, 0 ≤ L i)
    (hd : 0 ≤ d) (hp : 0 ≤ p) (hR : 0 ≤ R) (hr : R ≤ (1 : ℝ) / 175)
    (hmass : mass x = 1 - d) (hloss : p / 10 ≤ mass L)
    (hq : ∀ i, q i ≤ x i * x (Fin.ofNat 5 (i.val + 1)) - L i + (p + d) * R) :
    ∃ i, 25 * q i ≤ 1 := by
  apply five_cycle_defect_budget q x L d ((p + d) * R) hx hL hd
    (mul_nonneg (add_nonneg hp hd) hR) hmass hq
  nlinarith [mul_nonneg (add_nonneg hp hd) (sub_nonneg.mpr hr)]

end Erdos.P23.CycleDefectArithmetic
