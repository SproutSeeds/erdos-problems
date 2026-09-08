import P23MycielskiTwinLP

/-! Exact dual bounds with unrestricted total twin mass. A matching
certificate proves the maximum additive excess by a square identity.
Certificate existence on the entire original/apex domain is not assumed. -/

set_option autoImplicit false

namespace Erdos.P23.MycielskiFreeTwinMass

open Finset SimpleGraph
open Erdos.P23.MycielskiTwinLP Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiTemplate
noncomputable section
open scoped Classical

variable {J V : Type} [Fintype J] [Fintype V]

def dualExcess (P κ T : ℝ) : ℝ := P + 25 * κ ^ 2 / 4 - T * κ

theorem square_identity (P κ T B : ℝ) :
    P + κ * B - (T + B) ^ 2 / 25 =
      dualExcess P κ T - (B + T - 25 * κ / 2) ^ 2 / 25 := by
  unfold dualExcess
  ring

/-- Every nonnegative twin vector is covered; its total mass is free. -/
theorem exists_row_excess_le [Nonempty J]
    (p : J → ℝ) (m : J → V → ℝ) (mix : J → ℝ) (κ T : ℝ)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j * m j v) ≤ κ)
    (b : V → ℝ) (hb : ∀ v, 0 ≤ b v) :
    ∃ j, rowValue p m b j - (T + ∑ v, b v) ^ 2 / 25 ≤
      dualExcess (∑ j, mix j * p j) κ T -
        ((∑ v, b v) + T - 25 * κ / 2) ^ 2 / 25 := by
  obtain ⟨j, hj⟩ := exists_row_le_dual p m mix κ (∑ v, b v)
    hmix hsum hcol b hb rfl
  refine ⟨j, ?_⟩
  rw [← square_identity]
  linarith

theorem exists_row_sharp_bound [Nonempty J]
    (p : J → ℝ) (m : J → V → ℝ) (mix : J → ℝ) (κ T : ℝ)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j * m j v) ≤ κ)
    (hgap : dualExcess (∑ j, mix j * p j) κ T ≤ 0)
    (b : V → ℝ) (hb : ∀ v, 0 ≤ b v) :
    ∃ j, 25 * rowValue p m b j ≤ (T + ∑ v, b v) ^ 2 := by
  obtain ⟨j, hj⟩ := exists_row_excess_le p m mix κ T hmix hsum hcol b hb
  exact ⟨j, by nlinarith [sq_nonneg ((∑ v, b v) + T - 25 * κ / 2)]⟩

/-- The price floor follows from a nonnegative matching primal witness. -/
theorem matching_price_floor (bStar : V → ℝ) (κ T : ℝ)
    (hb : ∀ v, 0 ≤ bStar v) (hmass : ∑ v, bStar v = 25 * κ / 2 - T) :
    2 * T / 25 ≤ κ := by
  have hB : 0 ≤ ∑ v, bStar v := sum_nonneg (fun v _ ↦ hb v)
  linarith

/-- A matching pair certifies a global maximum over ALL twin masses.
At bStar every row has at least the certified excess and one has equality;
at every other nonnegative b at least one row has no larger excess. -/
theorem matching_all_masses [Nonempty J]
    (p : J → ℝ) (m : J → V → ℝ) (mix : J → ℝ) (κ T L : ℝ)
    (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j * m j v) ≤ κ)
    (bStar : V → ℝ) (hbStar : ∀ v, 0 ≤ bStar v)
    (hmass : ∑ v, bStar v = 25 * κ / 2 - T)
    (hlower : ∀ j, L ≤ rowValue p m bStar j)
    (hmatch : (∑ j, mix j * p j) + κ * (∑ v, bStar v) = L) :
    (∀ j, dualExcess (∑ i, mix i * p i) κ T ≤
      rowValue p m bStar j - (T + ∑ v, bStar v) ^ 2 / 25) ∧
    (∃ j, rowValue p m bStar j - (T + ∑ v, bStar v) ^ 2 / 25 =
      dualExcess (∑ i, mix i * p i) κ T) ∧
    (∀ b : V → ℝ, (∀ v, 0 ≤ b v) → ∃ j,
      rowValue p m b j - (T + ∑ v, b v) ^ 2 / 25 ≤
        dualExcess (∑ i, mix i * p i) κ T) := by
  have he : L - (T + ∑ v, bStar v) ^ 2 / 25 =
      dualExcess (∑ i, mix i * p i) κ T := by
    rw [← hmatch, square_identity, hmass]
    ring
  have hlo (j : J) : dualExcess (∑ i, mix i * p i) κ T ≤
      rowValue p m bStar j - (T + ∑ v, bStar v) ^ 2 / 25 := by
    rw [← he]
    linarith [hlower j]
  refine ⟨hlo, ?_, ?_⟩
  · obtain ⟨j, hj⟩ := exists_row_le_dual p m mix κ (∑ v, bStar v)
      hmix hsum hcol bStar hbStar rfl
    refine ⟨j, le_antisymm ?_ (hlo j)⟩
    rw [← he]
    linarith
  · intro b hb
    obtain ⟨j, hj⟩ := exists_row_excess_le p m mix κ T hmix hsum hcol b hb
    exact ⟨j, by nlinarith [sq_nonneg ((∑ v, b v) + T - 25 * κ / 2)]⟩

theorem completedCost_sharp_bound [Nonempty J]
    (G : SimpleGraph V) (a b : V → ℝ) (z T : ℝ) (cuts : J → V → Bool)
    (mix : J → ℝ) (κ : ℝ) (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j *
      min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true)) ≤ κ)
    (hgap : dualExcess (∑ j, mix j * cost G a (cuts j)) κ T ≤ 0)
    (hb : ∀ v, 0 ≤ b v) :
    ∃ j, 25 * completedCost G a b z (cuts j) ≤ (T + ∑ v, b v) ^ 2 := by
  simpa only [completedCost_affine] using exists_row_sharp_bound
    (fun j ↦ cost G a (cuts j))
    (fun j v ↦ min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true))
    mix κ T hmix hsum hcol hgap b hb

theorem exists_graph_cut_sharp_bound [Nonempty J]
    (G : SimpleGraph V) (a b : V → ℝ) (z T : ℝ) (cuts : J → V → Bool)
    (mix : J → ℝ) (κ : ℝ) (hmix : ∀ j, 0 ≤ mix j) (hsum : ∑ j, mix j = 1)
    (hcol : ∀ v, (∑ j, mix j *
      min (z + profile G a (cuts j) v false) (profile G a (cuts j) v true)) ≤ κ)
    (hgap : dualExcess (∑ j, mix j * cost G a (cuts j)) κ T ≤ 0)
    (hb : ∀ v, 0 ≤ b v) :
    ∃ d, 25 * cost (myc G) (weights a b z) d ≤ (T + ∑ v, b v) ^ 2 := by
  obtain ⟨j, hj⟩ := completedCost_sharp_bound G a b z T cuts mix κ hmix hsum hcol hgap hb
  exact ⟨coloring (cuts j) (optimalTwins G a z (cuts j)) false,
    by rw [cost_optimalTwins]; exact hj⟩

end
end Erdos.P23.MycielskiFreeTwinMass
