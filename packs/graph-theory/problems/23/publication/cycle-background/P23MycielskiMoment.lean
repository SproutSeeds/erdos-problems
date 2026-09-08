import P23MycielskiNormalForm

/-! Neighborhood cuts give global weighted-degree and density regions. -/

set_option autoImplicit false

namespace Erdos.P23.MycielskiMoment

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
open Erdos.P23.MycielskiNormalForm
noncomputable section
open scoped Classical

abbrev Node := Option (Fin 16 × Bool)

def degreeMoment (w : Node → ℝ) : ℝ := ∑ v, w v * degree (myc clebsch) w v ^ 2

theorem neighborhood_dominated (a b : Fin 16 → ℝ) (z : ℝ) (hb : ∀ v, 0 ≤ b v) (r : Node) :
    ∃ c, AdaptiveMenu c ∧ completedCost clebsch a b z c ≤
      cost (myc clebsch) (weights a b z) (neighborhood (myc clebsch) r) := by
  cases r with
  | none =>
    refine ⟨fun _ ↦ false, Or.inl rfl, ?_⟩
    have he : coloring (fun _ ↦ false) (fun _ ↦ true) false =
        neighborhood (myc clebsch) none := by
      funext v
      cases v with
      | none => simp [coloring, neighborhood, myc]
      | some v => rcases v with ⟨v, q⟩; cases q <;> simp [coloring, neighborhood, myc, mycAdj]
    simpa only [he] using completedCost_le_coloring clebsch a b z hb (fun _ ↦ false) (fun _ ↦ true)
  | some r =>
    rcases r with ⟨r, q⟩
    cases q
    · refine ⟨neighborhood clebsch r, Or.inr ⟨_, Or.inr ⟨r, rfl⟩, Or.inl rfl⟩, ?_⟩
      have he : coloring (neighborhood clebsch r) (neighborhood clebsch r) false =
          neighborhood (myc clebsch) (some (r, false)) := by
        funext v
        cases v with
        | none => simp [coloring, neighborhood, myc, mycAdj]
        | some v => rcases v with ⟨v, q⟩; cases q <;> simp [coloring, neighborhood, myc, mycAdj]
      simpa only [he] using completedCost_le_coloring clebsch a b z hb
        (neighborhood clebsch r) (neighborhood clebsch r)
    · refine ⟨fun v ↦ !(neighborhood clebsch r v),
        Or.inr ⟨_, Or.inr ⟨r, rfl⟩, Or.inr rfl⟩, ?_⟩
      have he : coloring (fun v ↦ !(neighborhood clebsch r v)) (fun _ ↦ true) false =
          fun v ↦ !(neighborhood (myc clebsch) (some (r, true)) v) := by
        funext v
        cases v with
        | none => simp [coloring, neighborhood, myc, mycAdj]
        | some v => rcases v with ⟨v, q⟩; cases q <;> simp [coloring, neighborhood, myc, mycAdj]
      simpa only [he, cost_complement] using
        completedCost_le_coloring clebsch a b z hb (fun v ↦ !(neighborhood clebsch r v)) (fun _ ↦ true)

theorem moment_menu_bound (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hS : 0 < mass a + mass b + z)
    (hregion : 25 * ((mass a + mass b + z) * orderedEdges (myc clebsch) (weights a b z) -
      2 * degreeMoment (weights a b z)) ≤ 2 * (mass a + mass b + z) ^ 3) : MenuBound a b z := by
  let w := weights a b z
  have hw := weights_nonneg a b z ha hb hz
  have hm : mass w = mass a + mass b + z := mass_weights a b z
  obtain ⟨r, hr⟩ := weighted_minimum w (fun r ↦ orderedMono (myc clebsch) w
    (neighborhood (myc clebsch) r)) hw (by rw [hm]; exact hS)
  rw [weighted_neighborhood_identity _ (myc_triangle_free clebsch clebsch_no_triangle), hm] at hr
  obtain ⟨c, hc, hcost⟩ := neighborhood_dominated a b z hb r
  refine ⟨c, hc, ?_⟩
  have hi : (mass a + mass b + z) *
      (25 * orderedMono (myc clebsch) w (neighborhood (myc clebsch) r)) ≤
      (mass a + mass b + z) * (2 * (mass a + mass b + z) ^ 2) := by
    dsimp only [degreeMoment] at hregion
    nlinarith
  have hj := (mul_le_mul_iff_right₀ hS).mp hi
  dsimp only [cost] at hcost
  dsimp only [w] at hj
  linarith

theorem dense_menu_bound (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hS : 0 < mass a + mass b + z)
    (hdense : 2 * (mass a + mass b + z) ^ 2 ≤
      5 * orderedEdges (myc clebsch) (weights a b z)) : MenuBound a b z := by
  let w := weights a b z
  have hw := weights_nonneg a b z ha hb hz
  have hm : mass w = mass a + mass b + z := mass_weights a b z
  obtain ⟨r, hr⟩ := exists_neighborhood_bound (myc clebsch)
    (myc_triangle_free clebsch clebsch_no_triangle) w hw (by rw [hm]; exact hS)
  obtain ⟨c, hc, hcost⟩ := neighborhood_dominated a b z hb r
  refine ⟨c, hc, ?_⟩
  rw [hm] at hr
  have hquad : 0 ≤ (5 * orderedEdges (myc clebsch) w - 2 * (mass a + mass b + z) ^ 2) *
      (10 * orderedEdges (myc clebsch) w - (mass a + mass b + z) ^ 2) :=
    mul_nonneg (by linarith) (by nlinarith [sq_nonneg (mass a + mass b + z)])
  have hi : (mass a + mass b + z) ^ 2 *
      (25 * orderedMono (myc clebsch) w (neighborhood (myc clebsch) r)) ≤
      (mass a + mass b + z) ^ 2 * (2 * (mass a + mass b + z) ^ 2) := by nlinarith
  have hj := (mul_le_mul_iff_right₀ (sq_pos_of_pos hS)).mp hi
  dsimp only [cost] at hcost
  dsimp only [w] at hj
  linarith

end
end Erdos.P23.MycielskiMoment
