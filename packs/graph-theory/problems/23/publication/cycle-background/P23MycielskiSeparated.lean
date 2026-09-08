import P23MycielskiSupport
import P23FiveLayerArithmetic

/-!
# Three adaptive cuts from separated original neighborhoods

A complete bipartite component and any isolated supported originals map
to a five-cycle after the Mycielski construction. Isolated original mass
joins the apex class. Three original colorings, with independently optimized
twins, satisfy the sharp square bound. This is a partial Step 4 result.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiSeparated

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiBoundary Erdos.P23.MycielskiSupport
noncomputable section
open scoped Classical

def cycleFive : SimpleGraph (Fin 5) where
  Adj u v := (u.val + 1) % 5 = v.val ∨ (v.val + 1) % 5 = u.val
  symm _ _ h := h.symm
  loopless u := by omega

def cycleCut (i : Fin 5) : Fin 5 → Bool :=
  ![![false, false, true, false, true],
    ![false, true, true, false, true],
    ![false, true, false, false, true],
    ![true, false, true, false, false],
    ![true, false, true, false, true]] i

theorem cycle_costs (w : Fin 5 → ℝ) :
    ∀ i : Fin 5, cost cycleFive w (cycleCut i) = w i * w (Fin.ofNat 5 (i.val + 1)) := by
  intro i
  fin_cases i <;>
    norm_num [cost, orderedMono, monoTerm, edgeTerm, cycleFive, cycleCut,
      Fin.sum_univ_succ] <;> ring_nf <;> rfl

variable {V : Type} [Fintype V]

omit [Fintype V] in
def cycleMap (c : V → Fin 3) (d : V → Bool) : Option (V × Bool) → Fin 5
  | none => 3
  | some (v, false) => if c v = 0 then 0 else if c v = 1 then 1 else 3
  | some (v, true) => if d v then 4 else 2

omit [Fintype V] in
def classCut (c : V → Fin 3) (j : Fin 3) (v : V) : Bool := decide (c v = j)

omit [Fintype V] in
def candidate (c : V → Fin 3) (i : Fin 5) : V → Bool :=
  ![fun _ ↦ false, classCut c 1, classCut c 1, classCut c 0, classCut c 0] i

omit [Fintype V] in
theorem cycle_coloring (c : V → Fin 3) (d : V → Bool) (i : Fin 5) :
    coloring (candidate c i) (fun v ↦ cycleCut i (if d v then 4 else 2)) false =
      cycleCut i ∘ cycleMap c d := by
  funext x
  cases x with
  | none => fin_cases i <;> rfl
  | some p =>
    rcases p with ⟨v, q⟩
    cases q
    · generalize hc : c v = k
      fin_cases i <;> fin_cases k <;>
        simp [coloring, candidate, classCut, cycleMap, cycleCut, hc]
    · rfl

/-- The minimum of the three original colorings fits the five-cycle budget. -/
theorem three_cut_bound (G : SimpleGraph V) (a b : V → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (c : V → Fin 3) (d : V → Bool)
    (hf : ∀ x y, (myc G).Adj x y → weights a b z x ≠ 0 → weights a b z y ≠ 0 →
      cycleFive.Adj (cycleMap c d x) (cycleMap c d y)) :
    ∃ e, (e = (fun _ ↦ false) ∨ e = classCut c 1 ∨ e = classCut c 0) ∧
      25 * completedCost G a b z e ≤ (mass a + mass b + z) ^ 2 := by
  let w := pushWeight (cycleMap c d) (weights a b z)
  have hw : ∀ v, 0 ≤ w v := by
    intro v
    apply sum_nonneg
    intro u _
    split_ifs <;> first | exact weights_nonneg a b z ha hb hz u | exact le_rfl
  have hmass : mass w = mass a + mass b + z := by
    dsimp only [w]
    rw [pushWeight_mass, mass_weights]
  let f := completedCost G a b z
  let m := min (f (fun _ ↦ false)) (min (f (classCut c 1)) (f (classCut c 0)))
  have hm (i : Fin 5) : m ≤ f (candidate c i) := by
    fin_cases i
    · exact min_le_left _ _
    · exact (min_le_right _ _).trans (min_le_left _ _)
    · exact (min_le_right _ _).trans (min_le_left _ _)
    · exact (min_le_right _ _).trans (min_le_right _ _)
    · exact (min_le_right _ _).trans (min_le_right _ _)
  have he (i : Fin 5) : m ≤ w i * w (Fin.ofNat 5 (i.val + 1)) := by
    have hp := cost_le_pushWeight (myc G) cycleFive (weights a b z)
      (weights_nonneg a b z ha hb hz) (cycleMap c d) hf (cycleCut i)
    have hc := completedCost_le_coloring G a b z hb (candidate c i)
      (fun v ↦ cycleCut i (if d v then 4 else 2))
    rw [cycle_coloring] at hc
    have h := (hm i).trans (hc.trans hp)
    change m ≤ cost cycleFive w (cycleCut i) at h
    rwa [cycle_costs] at h
  have hsum : w 0 + w 1 + w 2 + w 3 + w 4 = mass w := by
    simp [mass, Fin.sum_univ_succ]
    ring
  have hbound := Erdos.P23.FiveLayer.five_cycle_product_bound
    (w 0) (w 1) (w 2) (w 3) (w 4) m (mass w)
    (hw 0) (hw 1) (hw 2) (hw 3) (hw 4) (sum_nonneg fun v _ ↦ hw v)
    hsum (he 0) (he 1) (he 2) (he 3) (he 4)
  rw [hmass] at hbound
  by_cases h0 : f (fun _ ↦ false) ≤ min (f (classCut c 1)) (f (classCut c 0))
  · refine ⟨fun _ ↦ false, Or.inl rfl, ?_⟩
    simpa only [m, min_eq_left h0] using hbound
  · by_cases h1 : f (classCut c 1) ≤ f (classCut c 0)
    · refine ⟨classCut c 1, Or.inr (Or.inl rfl), ?_⟩
      simpa only [m, min_eq_right (lt_of_not_ge h0).le, min_eq_left h1] using hbound
    · refine ⟨classCut c 0, Or.inr (Or.inr rfl), ?_⟩
      simpa only [m, min_eq_right (lt_of_not_ge h0).le,
        min_eq_right (lt_of_not_ge h1).le] using hbound

omit [Fintype V] in
def Separated (G : SimpleGraph V) (s : V → Bool) (c : V → Fin 3) (d : V → Bool) : Prop :=
  (∀ u v, s u = true → s v = true → G.Adj u v →
    (c u = 0 ∧ c v = 1) ∨ (c u = 1 ∧ c v = 0)) ∧
  (∀ u v, s u = true → G.Adj u v →
    c u = 2 ∨ (c u = 0 ∧ d v = true) ∨ (c u = 1 ∧ d v = false))

omit [Fintype V] in
theorem separated_support_hom (G : SimpleGraph V) (s : V → Bool) (c : V → Fin 3) (d : V → Bool)
    (h : Separated G s c d) (a b : V → ℝ) (z : ℝ)
    (hs : ∀ v, s v = false → a v = 0) :
    ∀ x y, (myc G).Adj x y → weights a b z x ≠ 0 → weights a b z y ≠ 0 →
      cycleFive.Adj (cycleMap c d x) (cycleMap c d y) := by
  have hs' (u : V) (hu : a u ≠ 0) : s u = true := by
    cases hsu : s u
    · exact False.elim (hu (hs u hsu))
    · rfl
  intro x y hxy hx hy
  cases x with
  | none =>
    cases y with
    | none => exact False.elim hxy
    | some p =>
      rcases p with ⟨v, q⟩
      cases q
      · simp [myc, mycAdj] at hxy
      · cases hd : d v <;> norm_num [cycleFive, cycleMap, hd]
  | some p =>
    rcases p with ⟨u, q⟩
    cases y with
    | none =>
      cases q
      · simp [myc, mycAdj] at hxy
      · cases hd : d u <;> norm_num [cycleFive, cycleMap, hd]
    | some p =>
      rcases p with ⟨v, q'⟩
      cases q <;> cases q'
      · have hc := h.1 u v (hs' u hx) (hs' v hy) hxy.1
        rcases hc with ⟨hu, hv⟩ | ⟨hu, hv⟩ <;> norm_num [cycleFive, cycleMap, hu, hv]
      · have hc := h.2 u v (hs' u hx) hxy.1
        rcases hc with hu | ⟨hu, hd⟩ | ⟨hu, hd⟩
        · cases hd : d v <;> norm_num [cycleFive, cycleMap, hu, hd] <;> decide
        · norm_num [cycleFive, cycleMap, hu, hd]
        · norm_num [cycleFive, cycleMap, hu, hd]
      · have hc := h.2 v u (hs' v hy) hxy.1.symm
        rcases hc with hv | ⟨hv, hd⟩ | ⟨hv, hd⟩
        · cases hd : d u <;> norm_num [cycleFive, cycleMap, hv, hd] <;> decide
        · norm_num [cycleFive, cycleMap, hv, hd]
        · norm_num [cycleFive, cycleMap, hv, hd]
      · simp [myc, mycAdj] at hxy

theorem clebsch_separated_menu (s d : Fin 16 → Bool) (c : Fin 16 → Fin 3) (r t : Fin 16)
    (h : Separated clebsch s c d)
    (h0 : classCut c 0 = neighborhood clebsch r)
    (h1 : classCut c 1 = neighborhood clebsch t)
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hs : ∀ v, s v = false → a v = 0) :
    ∃ e, AdaptiveMenu e ∧ 25 * completedCost clebsch a b z e ≤
      (mass a + mass b + z) ^ 2 := by
  obtain ⟨e, he, hcost⟩ := three_cut_bound clebsch a b z ha hb hz c d
    (separated_support_hom clebsch s c d h a b z hs)
  refine ⟨e, ?_, hcost⟩
  rcases he with he | he | he
  · exact Or.inl he
  · exact Or.inr ⟨neighborhood clebsch t, Or.inr ⟨t, rfl⟩, Or.inl (he.trans h1)⟩
  · exact Or.inr ⟨neighborhood clebsch r, Or.inr ⟨r, rfl⟩, Or.inl (he.trans h0)⟩

omit [Fintype V] in
def BicliqueWithIsolates (G : SimpleGraph V) (s : V → Bool) (c : V → Fin 3) : Prop :=
  ∀ u v, s u = true → s v = true →
    (G.Adj u v ↔ (c u = 0 ∧ c v = 1) ∨ (c u = 1 ∧ c v = 0))

omit [Fintype V] in
def twinSide (G : SimpleGraph V) (s : V → Bool) (c : V → Fin 3) (v : V) : Bool :=
  decide (∃ u, s u = true ∧ c u = 0 ∧ G.Adj u v)

/-- Triangle-freeness prevents a twin from seeing both sides of a complete biclique. -/
theorem separated_of_biclique (G : SimpleGraph V)
    (hG : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (s : V → Bool) (c : V → Fin 3) (hc : BicliqueWithIsolates G s c) :
    Separated G s c (twinSide G s c) := by
  refine ⟨fun u v hu hv huv ↦ (hc u v hu hv).mp huv, ?_⟩
  intro u v hu huv
  have hclasses : ∀ i : Fin 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide
  rcases hclasses (c u) with h0 | h1 | h2
  · refine Or.inr (Or.inl ⟨h0, ?_⟩)
    simp only [twinSide, decide_eq_true_eq]
    exact ⟨u, hu, h0, huv⟩
  · refine Or.inr (Or.inr ⟨h1, ?_⟩)
    simp only [twinSide, decide_eq_false_iff_not]
    rintro ⟨x, hx, hx0, hxv⟩
    have hxu := (hc x u hx hu).mpr (Or.inl ⟨hx0, h1⟩)
    exact hG v x u hxu hxv.symm huv.symm
  · exact Or.inl h2

/-- This structural three-cut theorem holds for every finite triangle-free parent. -/
theorem biclique_with_isolates_bound (G : SimpleGraph V)
    (hG : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (s : V → Bool) (c : V → Fin 3) (hc : BicliqueWithIsolates G s c)
    (a b : V → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hs : ∀ v, s v = false → a v = 0) :
    ∃ e, (e = (fun _ ↦ false) ∨ e = classCut c 1 ∨ e = classCut c 0) ∧
      25 * completedCost G a b z e ≤ (mass a + mass b + z) ^ 2 := by
  exact three_cut_bound G a b z ha hb hz c (twinSide G s c)
    (separated_support_hom G s c (twinSide G s c)
      (separated_of_biclique G hG s c hc) a b z hs)

def rootClass (r t v : Fin 16) : Fin 3 :=
  if clebsch.Adj r v then 0 else if clebsch.Adj t v then 1 else 2

theorem rootClass_cuts (r t : Fin 16) (hrt : clebsch.Adj r t) :
    classCut (rootClass r t) 0 = neighborhood clebsch r ∧
    classCut (rootClass r t) 1 = neighborhood clebsch t := by
  constructor
  · funext v
    by_cases hr : clebsch.Adj r v <;> by_cases ht : clebsch.Adj t v <;>
      simp [classCut, rootClass, neighborhood, hr, ht]
  · funext v
    by_cases hr : clebsch.Adj r v
    · have ht : ¬clebsch.Adj t v := fun ht ↦ clebsch_no_triangle v r t hrt hr.symm ht.symm
      simp [classCut, rootClass, neighborhood, hr, ht]
    · by_cases ht : clebsch.Adj t v <;> simp [classCut, rootClass, neighborhood, hr, ht]

/-- A complete bipartite original component with any isolated originals
needs only the constant cut and the two endpoint-neighborhood cuts. -/
theorem clebsch_biclique_with_isolates (s : Fin 16 → Bool) (r t : Fin 16)
    (hrt : clebsch.Adj r t)
    (hsupport : BicliqueWithIsolates clebsch s (rootClass r t))
    (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hs : ∀ v, s v = false → a v = 0) :
    ∃ e, AdaptiveMenu e ∧ 25 * completedCost clebsch a b z e ≤
      (mass a + mass b + z) ^ 2 := by
  obtain ⟨h0, h1⟩ := rootClass_cuts r t hrt
  exact clebsch_separated_menu s (twinSide clebsch s (rootClass r t)) (rootClass r t) r t
    (separated_of_biclique clebsch clebsch_no_triangle s (rootClass r t) hsupport)
    h0 h1 a b z ha hb hz hs

end
end Erdos.P23.MycielskiSeparated
