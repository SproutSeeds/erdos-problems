import P23MycielskiTemplate

/-!
# Exact Mycielski cut completion and unit-mass normalization

This module identifies the explicit completion formula with actual graph
cuts. It does not prove the universal weighted square bound.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiCut

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.MycielskiTemplate
noncomputable section
open scoped Classical

variable {V : Type} [Fintype V]

/-- Every undirected edge is counted once. -/
def cost (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) : ℝ :=
  orderedMono G a c / 2

def weights (a b : V → ℝ) (z : ℝ) : Option (V × Bool) → ℝ
  | none => z
  | some (v, false) => a v
  | some (v, true) => b v

def coloring (c t : V → Bool) (q : Bool) : Option (V × Bool) → Bool
  | none => q
  | some (v, false) => c v
  | some (v, true) => t v

/-- Original-neighbor weight on a specified side of a parent cut. -/
def profile (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool)
    (v : V) (q : Bool) : ℝ :=
  ∑ u, if G.Adj v u ∧ c u = q then a u else 0

/-- The best completion for a fixed parent cut and apex color false. -/
def completedCost (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (c : V → Bool) : ℝ :=
  cost G a c + ∑ v, b v * min (z + profile G a c v false) (profile G a c v true)

private theorem sum_myc (f : Option (V × Bool) → ℝ) :
    (∑ x, f x) = f none + ∑ v, (f (some (v, false)) + f (some (v, true))) := by
  simp [Fintype.sum_option, Fintype.sum_prod_type, add_comm]

theorem mass_weights (a b : V → ℝ) (z : ℝ) :
    mass (weights a b z) = mass a + mass b + z := by
  unfold mass
  rw [sum_myc]
  simp only [weights, sum_add_distrib]
  ring

omit [Fintype V] in
theorem weights_nonneg (a b : V → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) :
    ∀ x, 0 ≤ weights a b z x := by
  intro x
  cases x with
  | none => exact hz
  | some p => rcases p with ⟨v, q⟩; cases q <;> simp [weights, ha, hb]

theorem cost_complement (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) :
    cost G a (fun v ↦ !(c v)) = cost G a c := by
  simp [cost, orderedMono, monoTerm]

theorem cost_scale (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) (r : ℝ) :
    cost G (fun v ↦ r * a v) c = r ^ 2 * cost G a c := by
  have hi (u v : V) : monoTerm G (fun w ↦ r * a w) c u v =
      r ^ 2 * monoTerm G a c u v := by
    by_cases hc : c u = c v <;> by_cases he : G.Adj u v <;>
      simp [monoTerm, edgeTerm, hc, he]
    ring
  simp only [cost, orderedMono, hi, ← mul_sum]
  ring

theorem mass_scale (a : V → ℝ) (r : ℝ) :
    mass (fun v ↦ r * a v) = r * mass a := by
  simp only [mass, mul_sum]

private theorem cross_sum (G : SimpleGraph V) (a b : V → ℝ) (c t : V → Bool) :
    (∑ v, ∑ u, if c v = t u then (if G.Adj v u then a v * b u else 0) else 0) =
      ∑ u, b u * profile G a c u (t u) := by
  rw [sum_comm]
  apply sum_congr rfl
  intro u _
  rw [profile, mul_sum]
  apply sum_congr rfl
  intro v _
  by_cases he : G.Adj u v <;> by_cases hc : c v = t u <;>
    simp [G.adj_comm v u, he, hc, mul_comm]

/-- Exact cost of any completion, with the apex fixed to false. -/
theorem cost_coloring (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (c t : V → Bool) :
    cost (myc G) (weights a b z) (coloring c t false) =
      cost G a c + ∑ v, b v *
        (if t v = false then z + profile G a c v false else profile G a c v true) := by
  have htwin (v : V) :
      (∑ u, if t v = c u then (if G.Adj v u then b v * a u else 0) else 0) =
        b v * profile G a c v (t v) := by
    rw [profile, mul_sum]
    apply sum_congr rfl
    intro u _
    by_cases he : G.Adj v u <;> by_cases hc : c u = t v <;>
      simp [he, hc, eq_comm]
  have hsplit (v : V) :
      b v * (if t v = false then z + profile G a c v false else profile G a c v true) =
        (if t v = false then z * b v else 0) + b v * profile G a c v (t v) := by
    cases h : t v <;> simp
    ring
  simp only [cost, orderedMono, sum_myc, sum_add_distrib]
  simp only [monoTerm, edgeTerm, myc, mycAdj, weights, coloring,
    Bool.false_eq_true, and_false, and_true,
    not_false_eq_true, not_true_eq_false, ite_false, ite_true,
    zero_add]
  simp only [ite_self, sum_const_zero, zero_add, add_zero, htwin, cross_sum,
    hsplit, sum_add_distrib]
  simp only [eq_comm, mul_comm]
  ring

/-- Nonnegative twin weights make the pointwise minima a lower bound for
every completion of the same parent cut. Zero weights are permitted. -/
theorem completedCost_le_coloring (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (hb : ∀ v, 0 ≤ b v) (c t : V → Bool) :
    completedCost G a b z c ≤ cost (myc G) (weights a b z) (coloring c t false) := by
  rw [cost_coloring]
  unfold completedCost
  apply add_le_add le_rfl
  apply sum_le_sum
  intro v _
  apply mul_le_mul_of_nonneg_left _ (hb v)
  cases h : t v <;> simp

/-- Choose false when the unweighted side costs tie. For a twin of weight
zero, either color has the same actual cost. -/
def optimalTwins (G : SimpleGraph V) (a : V → ℝ) (z : ℝ) (c : V → Bool) : V → Bool :=
  fun v ↦ if z + profile G a c v false ≤ profile G a c v true then false else true

/-- The explicit minimum is attained by a genuine graph cut. -/
theorem cost_optimalTwins (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (c : V → Bool) :
    cost (myc G) (weights a b z) (coloring c (optimalTwins G a z c) false) =
      completedCost G a b z c := by
  rw [cost_coloring]
  unfold completedCost
  congr 1
  apply sum_congr rfl
  intro v _
  by_cases h : z + profile G a c v false ≤ profile G a c v true
  · simp [optimalTwins, h]
  · simp [optimalTwins, h, min_eq_right (le_of_not_ge h)]

/-- Complementing an arbitrary graph cut fixes its apex without changing
its cost, after which the exact completion formula can only improve it. -/
theorem exists_parent_le_cut (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (hb : ∀ v, 0 ≤ b v) (d : Option (V × Bool) → Bool) :
    ∃ c : V → Bool, completedCost G a b z c ≤ cost (myc G) (weights a b z) d := by
  let d0 : Option (V × Bool) → Bool :=
    fun x ↦ if d none = false then d x else !(d x)
  have hn : d0 none = false := by cases h : d none <;> simp [d0, h]
  have hcost : cost (myc G) (weights a b z) d0 = cost (myc G) (weights a b z) d := by
    by_cases h : d none = false
    · simp [d0, h]
    · simpa [d0, h] using cost_complement (myc G) (weights a b z) d
  let c : V → Bool := fun v ↦ d0 (some (v, false))
  let t : V → Bool := fun v ↦ d0 (some (v, true))
  have hlift : coloring c t false = d0 := by
    funext x
    cases x with
    | none => exact hn.symm
    | some p => rcases p with ⟨v, q⟩; cases q <;> rfl
  refine ⟨c, ?_⟩
  calc
    _ ≤ cost (myc G) (weights a b z) (coloring c t false) :=
      completedCost_le_coloring G a b z hb c t
    _ = _ := by rw [hlift, hcost]

/-- For every budget, the formula and the actual graph have exactly the
same feasibility answer. This proves both directions of twin elimination. -/
theorem exists_cut_iff_completedCost (G : SimpleGraph V) (a b : V → ℝ) (z K : ℝ)
    (hb : ∀ v, 0 ≤ b v) :
    (∃ d, cost (myc G) (weights a b z) d ≤ K) ↔
      ∃ c, completedCost G a b z c ≤ K := by
  constructor
  · rintro ⟨d, hd⟩
    obtain ⟨c, hc⟩ := exists_parent_le_cut G a b z hb d
    exact ⟨c, hc.trans hd⟩
  · rintro ⟨c, hc⟩
    exact ⟨coloring c (optimalTwins G a z c) false, by rw [cost_optimalTwins]; exact hc⟩

/-- The same weighted square-bound problem on the unit mass simplex. -/
def UnitBound (G : SimpleGraph V) : Prop :=
  ∀ a : V → ℝ, (∀ v, 0 ≤ a v) → mass a = 1 →
    ∃ c : V → Bool, cost G a c ≤ 1 / 25

/-- Homogeneity reduces every nonzero mass to one. Total mass zero is
handled explicitly using nonnegativity of every vertex weight. -/
theorem weightedBound_iff_unitBound (G : SimpleGraph V) :
    WeightedBound G ↔ UnitBound G := by
  constructor
  · intro h a ha hm
    obtain ⟨c, hc⟩ := h a ha
    change 25 * cost G a c ≤ mass a ^ 2 at hc
    rw [hm] at hc
    exact ⟨c, by norm_num at hc ⊢; linarith⟩
  · intro h a ha
    have hs : 0 ≤ mass a := sum_nonneg (fun v _ ↦ ha v)
    by_cases hz : mass a = 0
    · have haz : a = fun _ ↦ 0 := by
        funext v
        have hv : a v ≤ mass a := single_le_sum (fun w _ ↦ ha w) (mem_univ v)
        exact le_antisymm (by linarith) (ha v)
      refine ⟨fun _ ↦ false, ?_⟩
      simp [haz, orderedMono, monoTerm, edgeTerm, mass]
    · let a0 : V → ℝ := fun v ↦ (mass a)⁻¹ * a v
      have ha0 : ∀ v, 0 ≤ a0 v := fun v ↦ mul_nonneg (inv_nonneg.mpr hs) (ha v)
      have hm : mass a0 = 1 := by
        change mass (fun v ↦ (mass a)⁻¹ * a v) = 1
        rw [mass_scale, inv_mul_cancel₀ hz]
      obtain ⟨c, hc⟩ := h a0 ha0 hm
      have hre : (fun v ↦ mass a * a0 v) = a := by
        funext v
        simp [a0, ← mul_assoc, mul_inv_cancel₀ hz]
      have hscale := cost_scale G a0 c (mass a)
      rw [hre] at hscale
      refine ⟨c, ?_⟩
      change 25 * cost G a c ≤ mass a ^ 2
      calc
        _ = mass a ^ 2 * (25 * cost G a0 c) := by rw [hscale]; ring
        _ ≤ mass a ^ 2 * 1 := mul_le_mul_of_nonneg_left (by linarith) (sq_nonneg _)
        _ = _ := mul_one _

/-- Exact normalized target for one Mycielski construction. -/
def UnitCompletedBound (G : SimpleGraph V) : Prop :=
  ∀ (a b : V → ℝ) (z : ℝ), (∀ v, 0 ≤ a v) → (∀ v, 0 ≤ b v) → 0 ≤ z →
    mass a + mass b + z = 1 → ∃ c, completedCost G a b z c ≤ 1 / 25

/-- The explicit unit-mass inequality is equivalent to the entire weighted
square bound on the constructed graph, including all zero-weight faces. -/
theorem weightedBound_myc_iff_unitCompletedBound (G : SimpleGraph V) :
    WeightedBound (myc G) ↔ UnitCompletedBound G := by
  rw [weightedBound_iff_unitBound]
  constructor
  · intro h a b z ha hb hz hm
    have hw := weights_nonneg a b z ha hb hz
    have hmass : mass (weights a b z) = 1 := by rw [mass_weights, hm]
    exact (exists_cut_iff_completedCost G a b z (1 / 25) hb).mp (h _ hw hmass)
  · intro h w hw hm
    let a : V → ℝ := fun v ↦ w (some (v, false))
    let b : V → ℝ := fun v ↦ w (some (v, true))
    let z : ℝ := w none
    have he : weights a b z = w := by
      funext x
      cases x with
      | none => rfl
      | some p => rcases p with ⟨v, q⟩; cases q <;> rfl
    have ha : ∀ v, 0 ≤ a v := fun v ↦ hw (some (v, false))
    have hb : ∀ v, 0 ≤ b v := fun v ↦ hw (some (v, true))
    have hz : 0 ≤ z := hw none
    have hmass : mass a + mass b + z = 1 := by rw [← mass_weights, he]; exact hm
    have hc := (exists_cut_iff_completedCost G a b z (1 / 25) hb).mpr
      (h a b z ha hb hz hmass)
    simpa only [he] using hc

theorem profile_partition (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) (v : V) :
    profile G a c v false + profile G a c v true = degree G a v := by
  unfold profile WeightedNeighborhood.degree
  rw [← sum_add_distrib]
  apply sum_congr rfl
  intro u _
  by_cases he : G.Adj v u <;> cases hc : c u <;> simp [he]

private theorem min_abs (x y : ℝ) : min x y = (x + y - |x - y|) / 2 := by
  rcases le_total x y with h | h
  · rw [min_eq_left h, abs_of_nonpos (sub_nonpos.mpr h)]; ring
  · rw [min_eq_right h, abs_of_nonneg (sub_nonneg.mpr h)]; ring

/-- Rewriting the exact cost exposes the saving supplied by the weighted
neighbor imbalance. This is an identity, not a lower bound on that saving. -/
theorem completedCost_gain_identity (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (c : V → Bool) :
    completedCost G a b z c = cost G a c +
      (z * mass b + (∑ v, b v * degree G a v) -
        ∑ v, b v * |z + profile G a c v false - profile G a c v true|) / 2 := by
  have hi (v : V) : b v * min (z + profile G a c v false) (profile G a c v true) =
      (z * b v + b v * degree G a v -
        b v * |z + profile G a c v false - profile G a c v true|) / 2 := by
    rw [min_abs, ← profile_partition G a c v]
    ring
  simp only [completedCost, hi, ← sum_div, sum_sub_distrib, sum_add_distrib, ← mul_sum, mass]

/-- Exact reformulation of any proposed cost budget as a required gain. -/
theorem completedCost_le_iff_gain (G : SimpleGraph V) (a b : V → ℝ) (z K : ℝ)
    (c : V → Bool) :
    completedCost G a b z c ≤ K ↔
      z * mass b + (∑ v, b v * degree G a v) - 2 * K ≤
        (∑ v, b v * |z + profile G a c v false - profile G a c v true|) -
          2 * cost G a c := by
  rw [completedCost_gain_identity]
  constructor <;> intro h <;> linarith

/-- Proving the normalized inequality at every recursive template would
settle the exact unrestricted problem. The all-stage bound is assumed. -/
theorem fullStatement_of_unitCompletedBounds
    (h : ∀ n, UnitCompletedBound (graph n)) : Erdos.P23.Full.FullStatement := by
  apply fullStatement_of_recurrence
  intro n _
  exact (weightedBound_myc_iff_unitCompletedBound (graph n)).mpr (h n)

end
end Erdos.P23.MycielskiCut
