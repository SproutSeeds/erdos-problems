import P23ClebschTransport

/-! Exact menu-preserving symmetries and five-cycle normalization. -/

set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000

namespace Erdos.P23.ClebschMenuTransport

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
open Erdos.P23.ClebschTransport

/-- The 24 permutations of the four generators other than 1. -/
def stabilizer (i : Fin 24) (v : Fin 16) : Fin 16 :=
  ![![0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
    ![0, 1, 2, 3, 4, 5, 6, 7, 15, 14, 13, 12, 11, 10, 9, 8],
    ![0, 1, 2, 3, 8, 9, 10, 11, 4, 5, 6, 7, 12, 13, 14, 15],
    ![0, 1, 2, 3, 8, 9, 10, 11, 15, 14, 13, 12, 7, 6, 5, 4],
    ![0, 1, 2, 3, 15, 14, 13, 12, 4, 5, 6, 7, 11, 10, 9, 8],
    ![0, 1, 2, 3, 15, 14, 13, 12, 8, 9, 10, 11, 7, 6, 5, 4],
    ![0, 1, 4, 5, 2, 3, 6, 7, 8, 9, 12, 13, 10, 11, 14, 15],
    ![0, 1, 4, 5, 2, 3, 6, 7, 15, 14, 11, 10, 13, 12, 9, 8],
    ![0, 1, 4, 5, 8, 9, 12, 13, 2, 3, 6, 7, 10, 11, 14, 15],
    ![0, 1, 4, 5, 8, 9, 12, 13, 15, 14, 11, 10, 7, 6, 3, 2],
    ![0, 1, 4, 5, 15, 14, 11, 10, 2, 3, 6, 7, 13, 12, 9, 8],
    ![0, 1, 4, 5, 15, 14, 11, 10, 8, 9, 12, 13, 7, 6, 3, 2],
    ![0, 1, 8, 9, 2, 3, 10, 11, 4, 5, 12, 13, 6, 7, 14, 15],
    ![0, 1, 8, 9, 2, 3, 10, 11, 15, 14, 7, 6, 13, 12, 5, 4],
    ![0, 1, 8, 9, 4, 5, 12, 13, 2, 3, 10, 11, 6, 7, 14, 15],
    ![0, 1, 8, 9, 4, 5, 12, 13, 15, 14, 7, 6, 11, 10, 3, 2],
    ![0, 1, 8, 9, 15, 14, 7, 6, 2, 3, 10, 11, 13, 12, 5, 4],
    ![0, 1, 8, 9, 15, 14, 7, 6, 4, 5, 12, 13, 11, 10, 3, 2],
    ![0, 1, 15, 14, 2, 3, 13, 12, 4, 5, 11, 10, 6, 7, 9, 8],
    ![0, 1, 15, 14, 2, 3, 13, 12, 8, 9, 7, 6, 10, 11, 5, 4],
    ![0, 1, 15, 14, 4, 5, 11, 10, 2, 3, 13, 12, 6, 7, 9, 8],
    ![0, 1, 15, 14, 4, 5, 11, 10, 8, 9, 7, 6, 12, 13, 3, 2],
    ![0, 1, 15, 14, 8, 9, 7, 6, 2, 3, 13, 12, 10, 11, 5, 4],
    ![0, 1, 15, 14, 8, 9, 7, 6, 4, 5, 11, 10, 12, 13, 3, 2]] i v

def select (x v y : Fin 16) : Fin 24 :=
  match 256 * x.val + 16 * v.val + y.val with
  | 888 => 16
  | 895 => 17
  | 948 => 13
  | 959 => 15
  | 964 => 12
  | 968 => 14
  | 1400 => 22
  | 1407 => 23
  | 1442 => 2
  | 1448 => 8
  | 1490 => 3
  | 1503 => 9
  | 2402 => 0
  | 2404 => 6
  | 2484 => 19
  | 2495 => 21
  | 2514 => 5
  | 2527 => 11
  | 3682 => 1
  | 3684 => 7
  | 3746 => 4
  | 3752 => 10
  | 3780 => 18
  | 3784 => 20
  | _ => 0

theorem stabilizer_graph : ∀ i u v,
    clebsch.Adj (stabilizer i u) (stabilizer i v) ↔ clebsch.Adj u v := by decide

theorem stabilizer_roots : ∀ i, stabilizer i 0 = 0 ∧ stabilizer i 1 = 1 := by decide

theorem stabilizer_surjective : ∀ i, Function.Surjective (stabilizer i) := by decide

theorem axisSwap_surjective : ∀ i, Function.Surjective (axisSwap i) := by decide

theorem translate_surjective : ∀ r, Function.Surjective (translate r) := by decide

theorem stabilizer_parity : ∀ k i, ∃ j, ∀ v, parityCut i (stabilizer k v) = parityCut j v := by decide

theorem axisSwap_parity : ∀ k i, ∃ j, ∀ v, parityCut i (axisSwap k v) = parityCut j v := by decide

theorem translate_parity : ∀ r i v, parityCut i (translate r v) =
    if parityCut i r then !(parityCut i v) else parityCut i v := by decide

theorem selected_triple : ∀ x v y,
    clebsch.Adj 1 x → clebsch.Adj x v → clebsch.Adj v y → clebsch.Adj y 0 →
      stabilizer (select x v y) x = 9 ∧ stabilizer (select x v y) v = 6 ∧
        stabilizer (select x v y) y = 2 := by decide

private theorem orientation_comp (c d e : Fin 16 → Bool) (f : Fin 16 → Fin 16)
    (hc : c = d ∨ c = fun v ↦ !(d v))
    (hd : d ∘ f = e ∨ d ∘ f = fun v ↦ !(e v)) :
    c ∘ f = e ∨ c ∘ f = fun v ↦ !(e v) := by
  rcases hc with rfl | rfl
  · exact hd
  · rcases hd with hd | hd
    · right
      funext v
      exact congrArg Bool.not (congrFun hd v)
    · left
      funext v
      have h := congrFun hd v
      change d (f v) = !(e v) at h
      change Bool.not (d (f v)) = e v
      rw [h, Bool.not_not]

theorem menu_comp (f : Fin 16 → Fin 16) (hf : Function.Surjective f)
    (hg : ∀ u v, clebsch.Adj (f u) (f v) ↔ clebsch.Adj u v)
    (hp : ∀ i, ∃ j, parityCut i ∘ f = parityCut j ∨
      parityCut i ∘ f = fun v ↦ !(parityCut j v))
    (c : Fin 16 → Bool) (hc : AdaptiveMenu c) : AdaptiveMenu (c ∘ f) := by
  rcases hc with rfl | ⟨d, hd, hc⟩
  · exact Or.inl rfl
  · rcases hd with ⟨i, rfl⟩ | ⟨r, rfl⟩
    · obtain ⟨j, hj⟩ := hp i
      exact Or.inr ⟨parityCut j, Or.inl ⟨j, rfl⟩, orientation_comp c (parityCut i) _ f hc hj⟩
    · obtain ⟨s, hs⟩ := hf r
      have he : neighborhood clebsch r ∘ f = neighborhood clebsch s := by
        funext v
        apply Bool.eq_iff_iff.mpr
        simp only [Function.comp_apply, neighborhood, decide_eq_true_eq]
        rw [← hs, hg]
      exact Or.inr ⟨neighborhood clebsch s, Or.inr ⟨s, rfl⟩,
        orientation_comp c _ _ f hc (Or.inl he)⟩

theorem stabilizer_menu (k : Fin 24) (c : Fin 16 → Bool) (hc : AdaptiveMenu c) :
    AdaptiveMenu (c ∘ stabilizer k) := by
  apply menu_comp (stabilizer k) (stabilizer_surjective k) (stabilizer_graph k) _ c hc
  intro i
  obtain ⟨j, hj⟩ := stabilizer_parity k i
  exact ⟨j, Or.inl (funext hj)⟩

theorem axisSwap_menu (k : Fin 5) (c : Fin 16 → Bool) (hc : AdaptiveMenu c) :
    AdaptiveMenu (c ∘ axisSwap k) := by
  apply menu_comp (axisSwap k) (axisSwap_surjective k) (axisSwap_graph k) _ c hc
  intro i
  obtain ⟨j, hj⟩ := axisSwap_parity k i
  exact ⟨j, Or.inl (funext hj)⟩

theorem translate_menu (r : Fin 16) (c : Fin 16 → Bool) (hc : AdaptiveMenu c) :
    AdaptiveMenu (c ∘ translate r) := by
  apply menu_comp (translate r) (translate_surjective r) (translate_graph r) _ c hc
  intro i
  refine ⟨i, ?_⟩
  cases hr : parityCut i r
  · left
    funext v
    simpa only [hr, Bool.false_eq_true, ↓reduceIte] using translate_parity r i v
  · right
    funext v
    simpa only [hr, ↓reduceIte] using translate_parity r i v

theorem normalize_menu (r s : Fin 16) (c : Fin 16 → Bool) (hc : AdaptiveMenu c) :
    AdaptiveMenu (c ∘ normalize r s) :=
  translate_menu r (c ∘ axisSwap (edgeType r s)) (axisSwap_menu (edgeType r s) c hc)

def normalizeCycle (r s x v y u : Fin 16) : Fin 16 :=
  stabilizer (select (normalize r s x) (normalize r s v) (normalize r s y)) (normalize r s u)

theorem normalizeCycle_graph (r s x v y u t : Fin 16) :
    clebsch.Adj (normalizeCycle r s x v y u) (normalizeCycle r s x v y t) ↔ clebsch.Adj u t :=
  (stabilizer_graph _ _ _).trans (normalize_graph r s u t)

theorem normalizeCycle_surjective (r s x v y : Fin 16) :
    Function.Surjective (normalizeCycle r s x v y) :=
  (stabilizer_surjective _).comp ((axisSwap_surjective _).comp (translate_surjective _))

theorem normalizeCycle_menu (r s x v y : Fin 16) (c : Fin 16 → Bool) (hc : AdaptiveMenu c) :
    AdaptiveMenu (c ∘ normalizeCycle r s x v y) :=
  normalize_menu r s _ (stabilizer_menu _ c hc)

theorem normalizeCycle_vertices (r s x v y : Fin 16)
    (hrs : clebsch.Adj r s) (hsx : clebsch.Adj s x) (hxv : clebsch.Adj x v)
    (hvy : clebsch.Adj v y) (hyr : clebsch.Adj y r) :
    normalizeCycle r s x v y r = 0 ∧ normalizeCycle r s x v y s = 1 ∧
      normalizeCycle r s x v y x = 9 ∧ normalizeCycle r s x v y v = 6 ∧
        normalizeCycle r s x v y y = 2 := by
  obtain ⟨hr, hs⟩ := normalize_roots r s hrs
  have h1 := (normalize_graph r s s x).mpr hsx
  have h2 := (normalize_graph r s x v).mpr hxv
  have h3 := (normalize_graph r s v y).mpr hvy
  have h4 := (normalize_graph r s y r).mpr hyr
  rw [hs] at h1
  rw [hr] at h4
  obtain ⟨hx, hv, hy⟩ := selected_triple _ _ _ h1 h2 h3 h4
  exact ⟨by simpa only [normalizeCycle, hr] using (stabilizer_roots _).1,
    by simpa only [normalizeCycle, hs] using (stabilizer_roots _).2, hx, hv, hy⟩

def lift (f : Fin 16 → Fin 16) : Option (Fin 16 × Bool) → Option (Fin 16 × Bool)
  | none => none
  | some (v, q) => some (f v, q)

theorem lift_graph (f : Fin 16 → Fin 16)
    (hf : ∀ u v, clebsch.Adj (f u) (f v) ↔ clebsch.Adj u v)
    (u v : Option (Fin 16 × Bool)) :
    (myc clebsch).Adj (lift f u) (lift f v) ↔ (myc clebsch).Adj u v := by
  cases u with
  | none => cases v <;> simp [lift, myc, mycAdj]
  | some u =>
    rcases u with ⟨u, p⟩
    cases v with
    | none => simp [lift, myc, mycAdj]
    | some v =>
      rcases v with ⟨v, q⟩
      cases p <;> cases q <;> simp [lift, myc, mycAdj, hf]

theorem lift_surjective (f : Fin 16 → Fin 16) (hf : Function.Surjective f) :
    Function.Surjective (lift f) := by
  intro v
  cases v with
  | none => exact ⟨none, rfl⟩
  | some p =>
    obtain ⟨u, hu⟩ := hf p.1
    exact ⟨some (u, p.2), by simp [lift, hu]⟩

end Erdos.P23.ClebschMenuTransport
