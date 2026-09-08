import P23MycielskiSeparated

/-!
# Cut perturbations and a five-cycle bound with an explicit error

These generic lemmas retain an exact linear term and bound the cost of
vertices outside a supported subgraph. They contain no universal square-bound
assumption. The concrete pentagon application is in P23MycielskiPentagon.
-/

set_option autoImplicit false

namespace Erdos.P23.CutPerturbation

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiBoundary
noncomputable section
open scoped Classical

variable {V : Type} [Fintype V]

def part (s : V → Bool) (w : V → ℝ) (v : V) : ℝ := if s v then w v else 0

omit [Fintype V] in
theorem part_nonneg (s : V → Bool) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v) :
    ∀ v, 0 ≤ part s w v := by
  intro v
  simp only [part]
  split_ifs <;> first | exact hw v | exact le_rfl

theorem part_mass_partition (s : V → Bool) (w : V → ℝ) :
    mass (part s w) + mass (part (fun v ↦ !(s v)) w) = mass w := by
  rw [mass, mass, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  cases hs : s v <;> simp [part, hs]

def linearCost (G : SimpleGraph V) (w d : V → ℝ) (c : V → Bool) : ℝ :=
  ∑ v, d v * profile G w c v (c v)

/-- An exact polynomial expansion, valid for signed directions and every real t. -/
theorem cost_expansion (G : SimpleGraph V) (w d : V → ℝ) (c : V → Bool) (t : ℝ) :
    cost G (fun v ↦ w v + t * d v) c =
      cost G w c + t * linearCost G w d c + t ^ 2 * cost G d c := by
  rw [cost_add, cost_scale]
  simp only [linearCost, mul_assoc, ← mul_sum]
  ring

theorem linear_self (G : SimpleGraph V) (w : V → ℝ) (c : V → Bool) :
    linearCost G w w c = 2 * cost G w c := by
  have h := cost_add G w w c
  have he : (fun v ↦ w v + w v) = fun v ↦ 2 * w v := by funext v; ring
  rw [he, cost_scale] at h
  change (2 : ℝ) ^ 2 * cost G w c = cost G w c + cost G w c + linearCost G w w c at h
  linarith

theorem cost_eq_of_support_agreement (G : SimpleGraph V) (w : V → ℝ)
    (c d : V → Bool) (h : ∀ v, w v ≠ 0 → c v = d v) :
    cost G w c = cost G w d := by
  unfold cost orderedMono
  congr 1
  apply sum_congr rfl
  intro u _
  apply sum_congr rfl
  intro v _
  by_cases hu : w u = 0
  · simp [monoTerm, edgeTerm, hu]
  by_cases hv : w v = 0
  · simp [monoTerm, edgeTerm, hv]
  simp [monoTerm, h u hu, h v hv]

/-- If no monochromatic edge joins a removed vertex to the core, the
cost lost on removal is at most removed mass times mass outside the core. -/
theorem cost_le_part_plus_error (G : SimpleGraph V) (w : V → ℝ)
    (hw : ∀ v, 0 ≤ w v) (good core : V → Bool) (c : V → Bool)
    (hcore : ∀ v, core v = true → good v = true)
    (hshield : ∀ u v, G.Adj u v → good u = false → core v = true → c u ≠ c v) :
    cost G w c ≤ cost G (part good w) c +
      mass (part (fun v ↦ !(good v)) w) * mass (part (fun v ↦ !(core v)) w) := by
  let b := part (fun v ↦ !(good v)) w
  let o := part (fun v ↦ !(core v)) w
  have hb := part_nonneg (fun v ↦ !(good v)) w hw
  have ho := part_nonneg (fun v ↦ !(core v)) w hw
  have hbad (u v : V) (hu : good u = false) (he : G.Adj u v) (hc : c u = c v) :
      core u = false ∧ core v = false := by
    constructor
    · cases hcu : core u
      · rfl
      · have hgu := hcore u hcu
        simp [hu] at hgu
    · cases hcv : core v
      · rfl
      · exact False.elim (hshield u v he hu hcv hc)
  have hterm (u v : V) : monoTerm G w c u v ≤
      monoTerm G (part good w) c u v + b u * o v + o u * b v := by
    by_cases he : G.Adj u v
    · by_cases hc : c u = c v
      · cases hu : good u <;> cases hv : good v
        · obtain ⟨hcu, hcv⟩ := hbad u v hu he hc
          simp [monoTerm, edgeTerm, part, b, o, he, hc, hu, hv, hcu, hcv]
          exact mul_nonneg (hw u) (hw v)
        · obtain ⟨hcu, hcv⟩ := hbad u v hu he hc
          simp [monoTerm, edgeTerm, part, b, o, he, hc, hu, hv, hcu, hcv]
        · obtain ⟨hcv, hcu⟩ := hbad v u hv he.symm hc.symm
          simp [monoTerm, edgeTerm, part, b, o, he, hc, hu, hv, hcu, hcv]
        · simp [monoTerm, edgeTerm, part, b, o, hu, hv]
      · simpa [monoTerm, hc] using add_nonneg (mul_nonneg (hb u) (ho v)) (mul_nonneg (ho u) (hb v))
    · simpa [monoTerm, edgeTerm, he] using
        add_nonneg (mul_nonneg (hb u) (ho v)) (mul_nonneg (ho u) (hb v))
  have hsum : orderedMono G w c ≤ orderedMono G (part good w) c +
      mass b * mass o + mass o * mass b := by
    calc
      _ ≤ ∑ u, ∑ v, (monoTerm G (part good w) c u v + b u * o v + o u * b v) :=
        sum_le_sum fun u _ ↦ sum_le_sum fun v _ ↦ hterm u v
      _ = _ := by simp only [orderedMono, mass, sum_add_distrib, ← mul_sum, ← sum_mul]
  unfold cost
  change orderedMono G w c / 2 ≤ orderedMono G (part good w) c / 2 + mass b * mass o
  nlinarith

/-- Five cyclic product bounds with a common error yield one explicit cut bound. -/
theorem five_cycle_error_bound (f x : Fin 5 → ℝ) (E : ℝ)
    (hx : ∀ i, 0 ≤ x i)
    (hf : ∀ i, f i ≤ x i * x (Fin.ofNat 5 (i.val + 1)) + E) :
    ∃ i, 25 * f i ≤ mass x ^ 2 + 25 * E := by
  obtain ⟨i, _, hi⟩ := Finset.exists_min_image (Finset.univ : Finset (Fin 5)) f Finset.univ_nonempty
  have hm (j : Fin 5) : f i - E ≤ x j * x (Fin.ofNat 5 (j.val + 1)) := by
    have h := hi j (mem_univ j)
    linarith [hf j]
  have hsum : x 0 + x 1 + x 2 + x 3 + x 4 = mass x := by
    simp [mass, Fin.sum_univ_succ]
    ring
  have h := Erdos.P23.FiveLayer.five_cycle_product_bound
    (x 0) (x 1) (x 2) (x 3) (x 4) (f i - E) (mass x)
    (hx 0) (hx 1) (hx 2) (hx 3) (hx 4) (sum_nonneg fun j _ ↦ hx j)
    hsum (hm 0) (hm 1) (hm 2) (hm 3) (hm 4)
  exact ⟨i, by linarith⟩

theorem error_region_arithmetic (S D R : ℝ) (hD : 0 ≤ D)
    (hregion : 25 * R + D ≤ 2 * S) :
    (S - D) ^ 2 + 25 * D * R ≤ S ^ 2 := by
  nlinarith [mul_nonneg hD (sub_nonneg.mpr hregion)]

end
end Erdos.P23.CutPerturbation
