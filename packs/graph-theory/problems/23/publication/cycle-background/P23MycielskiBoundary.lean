import P23MycielskiTwinLP
import P23WeightedClebsch

/-!
# Boundary inheritance and parameter regions for Mycielski cuts

The zero-apex face inherits the parent weighted bound. A quantitative
version also covers positive apex weights, and a constant parent cut
covers small total original mass. For Clebsch the cuts stay in the
43-row adaptive family. The remaining parameter region is not settled.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiBoundary

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
noncomputable section
open scoped Classical

variable {V : Type} [Fintype V]

def sideMass (b : V → ℝ) (c : V → Bool) (q : Bool) : ℝ :=
  ∑ v, if c v = q then b v else 0

theorem sideMass_partition (b : V → ℝ) (c : V → Bool) :
    sideMass b c false + sideMass b c true = mass b := by
  rw [sideMass, sideMass, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  cases c v <;> simp

theorem sideMass_complement (b : V → ℝ) (c : V → Bool) :
    sideMass b (fun v ↦ !(c v)) false = sideMass b c true := by
  apply sum_congr rfl
  intro v _
  cases h : c v <;> simp [h]

theorem mass_add (a b : V → ℝ) :
    mass (fun v ↦ a v + b v) = mass a + mass b := by
  exact sum_add_distrib

theorem cost_nonneg (G : SimpleGraph V) (a : V → ℝ)
    (ha : ∀ v, 0 ≤ a v) (c : V → Bool) : 0 ≤ cost G a c := by
  apply div_nonneg _ (by norm_num)
  apply sum_nonneg
  intro u _
  apply sum_nonneg
  intro v _
  simp only [monoTerm, edgeTerm]
  split_ifs <;> first | exact mul_nonneg (ha u) (ha v) | exact le_rfl

private theorem profile_cross_symm (G : SimpleGraph V) (a b : V → ℝ) (c : V → Bool) :
    (∑ v, a v * profile G b c v (c v)) = ∑ v, b v * profile G a c v (c v) := by
  simp only [profile, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro u _
  apply sum_congr rfl
  intro v _
  by_cases he : G.Adj u v <;> by_cases hc : c u = c v <;>
    simp [G.adj_comm, he, hc, eq_comm, mul_comm]

/-- Combining original and twin weights introduces exactly the cross
interaction and the nonnegative twin-twin cut term. -/
theorem cost_add (G : SimpleGraph V) (a b : V → ℝ) (c : V → Bool) :
    cost G (fun v ↦ a v + b v) c = cost G a c + cost G b c +
      ∑ v, b v * profile G a c v (c v) := by
  have hi (u v : V) : monoTerm G (fun w ↦ a w + b w) c u v =
      monoTerm G a c u v + monoTerm G b c u v +
        b u * (if G.Adj u v ∧ c v = c u then a v else 0) +
        a u * (if G.Adj u v ∧ c v = c u then b v else 0) := by
    by_cases he : G.Adj u v <;> by_cases hc : c u = c v <;>
      simp [monoTerm, edgeTerm, he, hc, eq_comm]
    all_goals ring
  have he : orderedMono G (fun v ↦ a v + b v) c = orderedMono G a c +
      orderedMono G b c + (∑ v, b v * profile G a c v (c v)) +
        ∑ v, a v * profile G b c v (c v) := by
    simp only [orderedMono, hi, sum_add_distrib, profile, mul_sum]
  rw [profile_cross_symm G a b c] at he
  unfold cost
  rw [he]
  ring

/-- Exact cost of giving each twin its original vertex's color. -/
theorem cost_clone (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ) (c : V → Bool) :
    cost (myc G) (weights a b z) (coloring c c false) =
      cost G (fun v ↦ a v + b v) c - cost G b c + z * sideMass b c false := by
  rw [cost_coloring, cost_add]
  have hi (v : V) :
      b v * (if c v = false then z + profile G a c v false else profile G a c v true) =
        b v * profile G a c v (c v) + z * (if c v = false then b v else 0) := by
    cases h : c v <;> simp
    all_goals ring
  simp only [hi, sum_add_distrib, ← mul_sum, sideMass]
  ring

/-- Orient the parent cut so the apex sees the smaller twin shore. -/
theorem exists_oriented_completed (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) (c : V → Bool) :
    ∃ d : V → Bool, (d = c ∨ d = fun v ↦ !(c v)) ∧
      completedCost G a b z d ≤ cost G (fun v ↦ a v + b v) c - cost G b c +
        z * mass b / 2 := by
  have hs := sideMass_partition b c
  by_cases h : sideMass b c false ≤ mass b / 2
  · refine ⟨c, Or.inl rfl, ?_⟩
    calc
      _ ≤ cost (myc G) (weights a b z) (coloring c c false) :=
        completedCost_le_coloring G a b z hb c c
      _ ≤ _ := by rw [cost_clone]; nlinarith [mul_le_mul_of_nonneg_left h hz]
  · refine ⟨fun v ↦ !(c v), Or.inr rfl, ?_⟩
    have ht : sideMass b c true ≤ mass b / 2 := by linarith
    calc
      _ ≤ cost (myc G) (weights a b z)
          (coloring (fun v ↦ !(c v)) (fun v ↦ !(c v)) false) :=
        completedCost_le_coloring G a b z hb _ _
      _ ≤ _ := by
        rw [cost_clone, cost_complement, cost_complement, sideMass_complement]
        nlinarith [mul_le_mul_of_nonneg_left ht hz]

/-- Any parent weighted theorem gives a quantitative bound on its lift.
The apex error term remains explicit. -/
theorem inherited_estimate (G : SimpleGraph V) (hG : WeightedBound G)
    (a b : V → ℝ) (z : ℝ) (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) :
    ∃ c, 25 * completedCost G a b z c ≤
      (mass a + mass b) ^ 2 + 25 * z * mass b / 2 := by
  obtain ⟨c, hc⟩ := hG (fun v ↦ a v + b v) (fun v ↦ add_nonneg (ha v) (hb v))
  change 25 * cost G (fun v ↦ a v + b v) c ≤ _ at hc
  rw [mass_add] at hc
  obtain ⟨d, _, hd⟩ := exists_oriented_completed G a b z hb hz c
  have hn := cost_nonneg G b hb c
  exact ⟨d, by linarith⟩

theorem zero_apex_bound (G : SimpleGraph V) (hG : WeightedBound G)
    (a b : V → ℝ) (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) :
    ∃ c, 25 * completedCost G a b 0 c ≤ (mass a + mass b) ^ 2 := by
  simpa using inherited_estimate G hG a b 0 ha hb (by norm_num)

/-- A scalar region where the inherited estimate meets the sharp budget. -/
theorem inherited_region_arithmetic (A B z : ℝ) (hz : 0 ≤ z)
    (hr : 21 * B ≤ 4 * A + 2 * z) :
    (A + B) ^ 2 + 25 * z * B / 2 ≤ (A + B + z) ^ 2 := by
  nlinarith [mul_nonneg hz (sub_nonneg.mpr hr)]

theorem inherited_region_bound (G : SimpleGraph V) (hG : WeightedBound G)
    (a b : V → ℝ) (z : ℝ) (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hr : 21 * mass b ≤ 4 * mass a + 2 * z) :
    ∃ c, 25 * completedCost G a b z c ≤ (mass a + mass b + z) ^ 2 := by
  obtain ⟨c, hc⟩ := inherited_estimate G hG a b z ha hb hz
  exact ⟨c, hc.trans (inherited_region_arithmetic _ _ _ hz hr)⟩

theorem zero_twin_mass_bound (G : SimpleGraph V) (hG : WeightedBound G)
    (a b : V → ℝ) (z : ℝ) (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hB : mass b = 0) :
    ∃ c, 25 * completedCost G a b z c ≤ (mass a + mass b + z) ^ 2 := by
  have hA : 0 ≤ mass a := sum_nonneg (fun v _ ↦ ha v)
  exact inherited_region_bound G hG a b z ha hb hz (by rw [hB]; linarith)

/-- The constant original cut avoids all cross and apex edges. -/
theorem cost_constant_originals (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ) :
    cost (myc G) (weights a b z) (coloring (fun _ ↦ false) (fun _ ↦ true) false) =
      orderedEdges G a / 2 := by
  rw [cost_coloring]
  simp [profile, cost, orderedMono, monoTerm, orderedEdges]

theorem independent_originals_zero (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (hi : ∀ u v, G.Adj u v → a u * a v = 0) :
    cost (myc G) (weights a b z) (coloring (fun _ ↦ false) (fun _ ↦ true) false) = 0 := by
  rw [cost_constant_originals]
  have he : orderedEdges G a = 0 := by
    apply sum_eq_zero
    intro u _
    apply sum_eq_zero
    intro v _
    by_cases h : G.Adj u v
    · simp [edgeTerm, h, hi u v h]
    · simp [edgeTerm, h]
  rw [he]
  norm_num

/-- The standard weighted Mantel bound follows from the existing
triangle-free neighborhood estimate and nonnegativity of cut cost. -/
theorem weighted_mantel (G : SimpleGraph V) (ht : TriangleFree G)
    (a : V → ℝ) (ha : ∀ v, 0 ≤ a v) :
    2 * orderedEdges G a ≤ mass a ^ 2 := by
  have hA : 0 ≤ mass a := sum_nonneg (fun v _ ↦ ha v)
  by_cases hpos : 0 < mass a
  · obtain ⟨r, hr⟩ := exists_neighborhood_bound G ht a ha hpos
    have hn := cost_nonneg G a ha (neighborhood G r)
    have hm : 0 ≤ mass a ^ 2 * orderedMono G a (neighborhood G r) :=
      mul_nonneg (sq_nonneg _) (by unfold cost at hn; linarith)
    by_contra h
    have hp : 0 < orderedEdges G a := by nlinarith [sq_nonneg (mass a)]
    have hq : 0 < 2 * orderedEdges G a - mass a ^ 2 := by linarith
    nlinarith [mul_pos hp hq]
  · have he : a = fun _ ↦ 0 := by
      funext v
      have hv : a v ≤ mass a := single_le_sum (fun u _ ↦ ha u) (mem_univ v)
      exact le_antisymm (by linarith) (ha v)
    simp [he, orderedEdges, edgeTerm, mass]

/-- This region holds for every triangle-free parent without assuming
its sharp weighted cut bound. -/
theorem small_original_mass_bound (G : SimpleGraph V) (ht : TriangleFree G)
    (a b : V → ℝ) (z : ℝ) (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v)
    (hr : 5 * mass a ≤ 2 * (mass a + mass b + z)) :
    25 * completedCost G a b z (fun _ ↦ false) ≤ (mass a + mass b + z) ^ 2 := by
  have hA : 0 ≤ mass a := sum_nonneg (fun v _ ↦ ha v)
  have hm := weighted_mantel G ht a ha
  have hc := completedCost_le_coloring G a b z hb (fun _ ↦ false) (fun _ ↦ true)
  rw [cost_constant_originals] at hc
  have hp := mul_nonneg (sub_nonneg.mpr hr)
    (show 0 ≤ 2 * (mass a + mass b + z) + 5 * mass a by linarith)
  nlinarith

/-- The same 42 oriented parent cuts and one constant cut as the exact LP. -/
def AdaptiveMenu (c : Fin 16 → Bool) : Prop :=
  c = (fun _ ↦ false) ∨ ∃ d,
    ((∃ i, d = parityCut i) ∨ (∃ r, d = neighborhood clebsch r)) ∧
      (c = d ∨ c = fun v ↦ !(d v))

theorem clebsch_inherited_estimate (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch a b z c ≤
      (mass a + mass b) ^ 2 + 25 * z * mass b / 2 := by
  obtain ⟨c, hmenu, hc⟩ := weighted_clebsch_menu (fun v ↦ a v + b v)
    (fun v ↦ add_nonneg (ha v) (hb v))
  rw [mass_add] at hc
  obtain ⟨d, hd, hcost⟩ := exists_oriented_completed clebsch a b z hb hz c
  have hn := cost_nonneg clebsch b hb c
  refine ⟨d, Or.inr ⟨c, hmenu, hd⟩, ?_⟩
  unfold cost at hcost hn
  linarith

/-- Whole parameter regions of the 43-cut inequality, including the
zero-apex, zero-twin, and zero-original boundary faces. -/
theorem clebsch_boundary_menu (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hr : z = 0 ∨ 21 * mass b ≤ 4 * mass a + 2 * z ∨
      5 * mass a ≤ 2 * (mass a + mass b + z)) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch a b z c ≤
      (mass a + mass b + z) ^ 2 := by
  rcases hr with hz0 | hr | hr
  · subst z
    simpa using clebsch_inherited_estimate a b 0 ha hb (by norm_num)
  · obtain ⟨c, hm, hc⟩ := clebsch_inherited_estimate a b z ha hb hz
    exact ⟨c, hm, hc.trans (inherited_region_arithmetic _ _ _ hz hr)⟩
  · exact ⟨fun _ ↦ false, Or.inl rfl,
      small_original_mass_bound clebsch clebsch_no_triangle a b z ha hb hr⟩

theorem clebsch_boundary_graph (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hr : z = 0 ∨ 21 * mass b ≤ 4 * mass a + 2 * z ∨
      5 * mass a ≤ 2 * (mass a + mass b + z)) :
    ∃ d, 25 * cost (myc clebsch) (weights a b z) d ≤ (mass a + mass b + z) ^ 2 := by
  obtain ⟨c, _, hc⟩ := clebsch_boundary_menu a b z ha hb hz hr
  exact ⟨coloring c (optimalTwins clebsch a z c) false, by rw [cost_optimalTwins]; exact hc⟩

/-- Any unit-mass failure of the selected family must lie in this strict
remaining region. This is a necessary condition, not a failure witness. -/
theorem clebsch_failure_region (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hmass : mass a + mass b + z = 1)
    (hfail : ∀ c, AdaptiveMenu c → (1 : ℝ) / 25 < completedCost clebsch a b z c) :
    0 < z ∧ (2 : ℝ) / 5 < mass a ∧ (4 - 2 * z) / 25 < mass b := by
  have hn : ¬(z = 0 ∨ 21 * mass b ≤ 4 * mass a + 2 * z ∨
      5 * mass a ≤ 2 * (mass a + mass b + z)) := by
    intro hr
    obtain ⟨c, hmenu, hc⟩ := clebsch_boundary_menu a b z ha hb hz hr
    rw [hmass] at hc
    have hf := hfail c hmenu
    norm_num at hc
    linarith
  push_neg at hn
  exact ⟨lt_of_le_of_ne hz (Ne.symm hn.1), by linarith [hn.2.2], by linarith [hn.2.1]⟩

/-- Zero-weight vertices may be ignored when transferring a weighted
bound along a homomorphism. This applies to entire fixed-support faces. -/
theorem bound_of_support_hom {W : Type} [Fintype W]
    (G : SimpleGraph V) (H : SimpleGraph W) (hH : WeightedBound H)
    (a : V → ℝ) (ha : ∀ v, 0 ≤ a v) (f : V → W)
    (hf : ∀ u v, G.Adj u v → a u ≠ 0 → a v ≠ 0 → H.Adj (f u) (f v)) :
    ∃ c, 25 * cost G a c ≤ mass a ^ 2 := by
  let G0 : SimpleGraph V := {
    Adj := fun u v ↦ G.Adj u v ∧ a u ≠ 0 ∧ a v ≠ 0
    symm := by intro u v h; exact ⟨h.1.symm, h.2.2, h.2.1⟩
    loopless := by intro v h; exact G.loopless v h.1 }
  have h0 : WeightedBound G0 := weightedBound_of_hom G0 H f
    (fun u v h ↦ hf u v h.1 h.2.1 h.2.2) hH
  obtain ⟨c, hc⟩ := h0 a ha
  have he : orderedMono G0 a c = orderedMono G a c := by
    apply sum_congr rfl
    intro u _
    apply sum_congr rfl
    intro v _
    by_cases hu : a u = 0 <;> by_cases hv : a v = 0 <;>
      simp [G0, monoTerm, edgeTerm, hu, hv]
  rw [he] at hc
  exact ⟨c, hc⟩

private theorem cost_eq_profile (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) :
    cost G a c = (∑ v, a v * profile G a c v (c v)) / 2 := by
  unfold cost orderedMono
  congr 1
  apply sum_congr rfl
  intro v _
  rw [profile, mul_sum]
  apply sum_congr rfl
  intro u _
  by_cases he : G.Adj v u
  · by_cases hc : c v = c u
    · simp [monoTerm, edgeTerm, he, hc]
    · simp [monoTerm, he, hc, Ne.symm hc]
  · simp [monoTerm, edgeTerm, he]

private theorem profile_complement (G : SimpleGraph V) (a : V → ℝ)
    (c : V → Bool) (v : V) (q : Bool) :
    profile G a (fun u ↦ !(c u)) v q = profile G a c v (!q) := by
  apply sum_congr rfl
  intro u _
  cases h : c u <;> cases q <;> simp [h]

set_option maxRecDepth 20000 in
private theorem parity_zero_neighbor_counts : ∀ v : Fin 16,
    (∑ u : Fin 16, if clebsch.Adj v u ∧ parityCut 0 u = parityCut 0 v then (1 : ℕ) else 0) = 1 ∧
    (∑ u : Fin 16, if clebsch.Adj v u ∧ parityCut 0 u = !(parityCut 0 v) then (1 : ℕ) else 0) = 4 := by
  decide

private theorem uniform_profiles (α : ℝ) (v : Fin 16) :
    profile clebsch (fun _ ↦ α) (parityCut 0) v (parityCut 0 v) = α ∧
    profile clebsch (fun _ ↦ α) (parityCut 0) v (!(parityCut 0 v)) = 4 * α := by
  have h1 : (∑ u : Fin 16,
      if clebsch.Adj v u ∧ parityCut 0 u = parityCut 0 v then (1 : ℝ) else 0) = 1 := by
    exact_mod_cast (parity_zero_neighbor_counts v).1
  have h4 : (∑ u : Fin 16,
      if clebsch.Adj v u ∧ parityCut 0 u = !(parityCut 0 v) then (1 : ℝ) else 0) = 4 := by
    exact_mod_cast (parity_zero_neighbor_counts v).2
  have hscale (q : Bool) : profile clebsch (fun _ ↦ α) (parityCut 0) v q =
      (∑ u : Fin 16, if clebsch.Adj v u ∧ parityCut 0 u = q then (1 : ℝ) else 0) * α := by
    rw [sum_mul]
    apply sum_congr rfl
    intro u _
    split_ifs <;> simp
  constructor
  · rw [hscale, h1, one_mul]
  · rw [hscale, h4]

/-- The two parity orientations used by the unit LP certificate give
this exact average for every common original weight, apex and twin vector. -/
theorem uniform_two_cut_identity (α : ℝ) (b : Fin 16 → ℝ) (z : ℝ)
    (hα : 0 ≤ α) (hz : 0 ≤ z) :
    completedCost clebsch (fun _ ↦ α) b z (parityCut 0) +
      completedCost clebsch (fun _ ↦ α) b z (fun v ↦ !(parityCut 0 v)) =
        16 * α ^ 2 + (2 * α + min z (3 * α)) * mass b := by
  have hc : cost clebsch (fun _ ↦ α) (parityCut 0) = 8 * α ^ 2 := by
    rw [cost_eq_profile]
    simp only [(uniform_profiles α _).1]
    norm_num
    ring
  have hmin : min (z + α) (4 * α) = α + min z (3 * α) := by
    by_cases h : z ≤ 3 * α
    · rw [min_eq_left h, min_eq_left (by linarith)]
      ring
    · rw [min_eq_right (le_of_not_ge h), min_eq_right (by linarith)]
      ring
  have hother : min (z + 4 * α) α = α := min_eq_right (by linarith)
  have hv (v : Fin 16) :
      min (z + profile clebsch (fun _ ↦ α) (parityCut 0) v false)
          (profile clebsch (fun _ ↦ α) (parityCut 0) v true) +
        min (z + profile clebsch (fun _ ↦ α) (fun u ↦ !(parityCut 0 u)) v false)
          (profile clebsch (fun _ ↦ α) (fun u ↦ !(parityCut 0 u)) v true) =
            2 * α + min z (3 * α) := by
    simp only [profile_complement, Bool.not_false, Bool.not_true]
    obtain ⟨hs, ho⟩ := uniform_profiles α v
    cases h : parityCut 0 v
    · simp only [h, Bool.not_false] at hs ho
      rw [hs, ho, hmin, hother]
      ring
    · simp only [h, Bool.not_true] at hs ho
      rw [hs, ho, hmin, hother]
      ring
  simp only [completedCost, cost_complement, hc]
  have hsum : (∑ v, b v * min (z + profile clebsch (fun _ ↦ α) (parityCut 0) v false)
      (profile clebsch (fun _ ↦ α) (parityCut 0) v true)) +
      (∑ v, b v * min (z + profile clebsch (fun _ ↦ α) (fun u ↦ !(parityCut 0 u)) v false)
        (profile clebsch (fun _ ↦ α) (fun u ↦ !(parityCut 0 u)) v true)) =
        (2 * α + min z (3 * α)) * mass b := by
    rw [← sum_add_distrib]
    simp only [← mul_add, hv, ← sum_mul, mass]
    ring
  linarith

/-- Two exact sums of squares cover both phases of the two-cut formula. -/
theorem uniform_two_cut_arithmetic (α B z : ℝ) (hα : 0 ≤ α) (hB : 0 ≤ B) (hz : 0 ≤ z) :
    25 * (8 * α ^ 2 + B * (α + min z (3 * α) / 2)) ≤ (16 * α + B + z) ^ 2 := by
  by_cases h : z ≤ 3 * α
  · rw [min_eq_left h]
    have h1 := mul_nonneg hα (show 0 ≤ 4 * α - z by linarith)
    have h2 := mul_nonneg hz (sub_nonneg.mpr h)
    nlinarith [sq_nonneg (4 * B + 14 * α - 21 * z)]
  · rw [min_eq_right (le_of_not_ge h)]
    have h1 := mul_nonneg (show 0 ≤ z - 3 * α by linarith)
      (show 0 ≤ 35 * α + 2 * B + z by linarith)
    nlinarith [sq_nonneg (4 * B - 49 * α), sq_nonneg α]

/-- All apex and twin weights are allowed when the sixteen original
weights are equal. This extends the unit LP's two-cut certificate. -/
theorem clebsch_uniform_originals (α : ℝ) (b : Fin 16 → ℝ) (z : ℝ)
    (hα : 0 ≤ α) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch (fun _ ↦ α) b z c ≤
      (16 * α + mass b + z) ^ 2 := by
  have he := uniform_two_cut_identity α b z hα hz
  have hB : 0 ≤ mass b := sum_nonneg (fun v _ ↦ hb v)
  have ha := uniform_two_cut_arithmetic α (mass b) z hα hB hz
  have hm : ((∃ i, parityCut 0 = parityCut i) ∨
      (∃ r, parityCut 0 = neighborhood clebsch r)) := Or.inl ⟨0, rfl⟩
  by_cases h : 25 * completedCost clebsch (fun _ ↦ α) b z (parityCut 0) ≤
      (16 * α + mass b + z) ^ 2
  · exact ⟨parityCut 0, Or.inr ⟨parityCut 0, hm, Or.inl rfl⟩, h⟩
  · refine ⟨fun v ↦ !(parityCut 0 v), Or.inr ⟨parityCut 0, hm, Or.inr rfl⟩, ?_⟩
    nlinarith

end
end Erdos.P23.MycielskiBoundary
