import P23MycielskiBoundary

/-!
# Transferring the 43-cut bound through original-fixing support maps

The map fixes the original vertices with positive weight, sends the apex
back into Clebsch, and sends every twin to a common neighbor of its
supported original neighbors and the apex image. All twin and apex weights
are arbitrary. This gives support faces, not the all-weight theorem.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiSupport

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiBoundary
noncomputable section
open scoped Classical

variable {V W : Type} [Fintype V] [Fintype W]

/-- A fixed target coloring pulls back with no greater cost when every
positive-weight source edge maps to a target edge. -/
theorem cost_le_pushWeight (G : SimpleGraph V) (H : SimpleGraph W)
    (a : V → ℝ) (ha : ∀ v, 0 ≤ a v) (f : V → W)
    (hf : ∀ u v, G.Adj u v → a u ≠ 0 → a v ≠ 0 → H.Adj (f u) (f v))
    (c : W → Bool) : cost G a (c ∘ f) ≤ cost H (pushWeight f a) c := by
  let K : W → W → ℝ := fun u v ↦ if c u = c v ∧ H.Adj u v then 1 else 0
  have hterm (u v : W) : monoTerm H (pushWeight f a) c u v =
      pushWeight f a u * (pushWeight f a v * K u v) := by
    by_cases he : H.Adj u v <;> by_cases hc : c u = c v <;>
      simp [monoTerm, edgeTerm, K, he, hc]
  have heq : orderedMono H (pushWeight f a) c =
      ∑ u, ∑ v, a u * (a v * K (f u) (f v)) := by
    calc
      _ = ∑ u, pushWeight f a u * (∑ v, pushWeight f a v * K u v) := by
        simp only [orderedMono, hterm, mul_sum]
      _ = ∑ u, a u * (∑ v, pushWeight f a v * K (f u) v) :=
        pushWeight_sum f a (fun u ↦ ∑ v, pushWeight f a v * K u v)
      _ = _ := by simp only [pushWeight_sum, mul_sum]
  apply div_le_div_of_nonneg_right _ (by norm_num)
  rw [heq]
  apply sum_le_sum
  intro u _
  apply sum_le_sum
  intro v _
  by_cases hu : a u = 0
  · simp [monoTerm, edgeTerm, hu]
  by_cases hv : a v = 0
  · simp [monoTerm, edgeTerm, hv]
  by_cases he : G.Adj u v
  · by_cases hc : c (f u) = c (f v) <;>
      simp [monoTerm, edgeTerm, Function.comp_apply, he, hc, K, hf u v he hu hv]
  · have hk : 0 ≤ K (f u) (f v) := by simp only [K]; split_ifs <;> norm_num
    have hpos := mul_nonneg (ha u) (mul_nonneg (ha v) hk)
    simpa [monoTerm, edgeTerm, he] using hpos

omit [Fintype V] in
def liftMap (r : V) (t : V → V) : Option (V × Bool) → V
  | none => r
  | some (v, false) => v
  | some (v, true) => t v

omit [Fintype V] in
def SupportMap (G : SimpleGraph V) (s : V → Bool) (r : V) (t : V → V) : Prop :=
  (∀ v, G.Adj r (t v)) ∧ (∀ u v, s u = true → G.Adj u v → G.Adj u (t v))

omit [Fintype V] in
theorem liftMap_support_hom (G : SimpleGraph V) (s : V → Bool) (r : V) (t : V → V)
    (ht : SupportMap G s r t) (a b : V → ℝ) (z : ℝ)
    (hs : ∀ v, s v = false → a v = 0) :
    ∀ x y, (myc G).Adj x y → weights a b z x ≠ 0 → weights a b z y ≠ 0 →
      G.Adj (liftMap r t x) (liftMap r t y) := by
  have hsupport (u : V) (hu : a u ≠ 0) : s u = true := by
    cases h : s u
    · exact False.elim (hu (hs u h))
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
      · exact ht.1 v
  | some p =>
    rcases p with ⟨u, q⟩
    cases y with
    | none =>
      cases q
      · simp [myc, mycAdj] at hxy
      · exact (ht.1 u).symm
    | some p =>
      rcases p with ⟨v, q'⟩
      cases q <;> cases q'
      · exact hxy.1
      · exact ht.2 u v (hsupport u hx) hxy.1
      · exact (ht.2 v u (hsupport v hy) hxy.1.symm).symm
      · simp [myc, mycAdj] at hxy

/-- A target parent cut, or its complement, belongs to the same parent
menu and completes no worse than the corresponding pulled-back cut. -/
theorem completed_le_pushWeight (G : SimpleGraph V) (s : V → Bool) (r : V) (t : V → V)
    (ht : SupportMap G s r t) (a b : V → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hs : ∀ v, s v = false → a v = 0) (c : V → Bool) :
    ∃ d : V → Bool, (d = c ∨ d = fun v ↦ !(c v)) ∧
      completedCost G a b z d ≤ cost G (pushWeight (liftMap r t) (weights a b z)) c := by
  have hp := cost_le_pushWeight (myc G) G (weights a b z)
    (weights_nonneg a b z ha hb hz) (liftMap r t) (liftMap_support_hom G s r t ht a b z hs) c
  cases h : c r
  · have he : coloring c (fun v ↦ c (t v)) false = c ∘ liftMap r t := by
      funext x
      cases x with
      | none => simpa [coloring, liftMap] using h.symm
      | some p => rcases p with ⟨v, q⟩; cases q <;> rfl
    refine ⟨c, Or.inl rfl, ?_⟩
    have hc := completedCost_le_coloring G a b z hb c (fun v ↦ c (t v))
    rw [he] at hc
    exact hc.trans hp
  · have he : coloring (fun v ↦ !(c v)) (fun v ↦ !(c (t v))) false =
        fun x ↦ !((c ∘ liftMap r t) x) := by
      funext x
      cases x with
      | none => simp [coloring, liftMap, h]
      | some p => rcases p with ⟨v, q⟩; cases q <;> rfl
    refine ⟨fun v ↦ !(c v), Or.inr rfl, ?_⟩
    have hc := completedCost_le_coloring G a b z hb (fun v ↦ !(c v)) (fun v ↦ !(c (t v)))
    rw [he, cost_complement] at hc
    exact hc.trans hp

/-- A certified support map proves the actual 43-cut inequality for
every real weighting on that original support, with arbitrary twins and apex. -/
theorem clebsch_support_menu (s : Fin 16 → Bool) (r : Fin 16) (t : Fin 16 → Fin 16)
    (ht : SupportMap clebsch s r t) (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hs : ∀ v, s v = false → a v = 0) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch a b z c ≤
      (mass a + mass b + z) ^ 2 := by
  let w := pushWeight (liftMap r t) (weights a b z)
  have hw : ∀ u, 0 ≤ w u := by
    intro u
    apply sum_nonneg
    intro v _
    split_ifs <;> first | exact weights_nonneg a b z ha hb hz v | exact le_rfl
  obtain ⟨c, hmenu, hc⟩ := weighted_clebsch_menu w hw
  have hm : mass w = mass a + mass b + z := by
    dsimp only [w]
    rw [pushWeight_mass, mass_weights]
  rw [hm] at hc
  obtain ⟨d, hd, hcost⟩ := completed_le_pushWeight clebsch s r t ht a b z ha hb hz hs c
  refine ⟨d, Or.inr ⟨c, hmenu, hd⟩, ?_⟩
  change completedCost clebsch a b z d ≤ cost clebsch w c at hcost
  unfold cost at hcost
  linarith

theorem clebsch_support_graph (s : Fin 16 → Bool) (r : Fin 16) (t : Fin 16 → Fin 16)
    (ht : SupportMap clebsch s r t) (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hs : ∀ v, s v = false → a v = 0) :
    ∃ d, 25 * cost (myc clebsch) (weights a b z) d ≤ (mass a + mass b + z) ^ 2 := by
  obtain ⟨c, _, hc⟩ := clebsch_support_menu s r t ht a b z ha hb hz hs
  exact ⟨coloring c (optimalTwins clebsch a z c) false, by rw [cost_optimalTwins]; exact hc⟩

end
end Erdos.P23.MycielskiSupport
