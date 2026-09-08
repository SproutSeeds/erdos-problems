import P23MaxCut
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

/-!
# Weighted neighborhood cuts and a two-regime cut selection lemma

All masses count ordered edge pairs. The weighted neighborhood identity is
the elementary triangle-free degree-square estimate used by EFPS and BCL.
The five-cut hypothesis in the selection theorem is explicit; no universal
existence of that family is asserted. Zero vertex weights are allowed.
-/

set_option autoImplicit false

namespace Erdos.P23.WeightedNeighborhood

open Finset SimpleGraph
noncomputable section
open scoped Classical

variable {V : Type} [Fintype V]

def mass (a : V → ℝ) : ℝ := ∑ u, a u

def degree (G : SimpleGraph V) (a : V → ℝ) (u : V) : ℝ :=
  ∑ v, if G.Adj u v then a v else 0

def edgeTerm (G : SimpleGraph V) (a : V → ℝ) (u v : V) : ℝ :=
  if G.Adj u v then a u * a v else 0

def orderedEdges (G : SimpleGraph V) (a : V → ℝ) : ℝ :=
  ∑ u, ∑ v, edgeTerm G a u v

def monoTerm (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) (u v : V) : ℝ :=
  if c u = c v then edgeTerm G a u v else 0

def orderedMono (G : SimpleGraph V) (a : V → ℝ) (c : V → Bool) : ℝ :=
  ∑ u, ∑ v, monoTerm G a c u v

def neighborhood (G : SimpleGraph V) (r : V) (u : V) : Bool := decide (G.Adj r u)

/-- Unit weights recover twice the ordinary number of monochromatic edges. -/
theorem orderedMono_one (G : SimpleGraph V) (c : V → Bool) :
    orderedMono G (fun _ ↦ 1) c =
      2 * (Erdos.P23.MaxCut.edgeCount (Erdos.P23.MaxCut.monochromaticGraph G c) : ℝ) := by
  classical
  let H := Erdos.P23.MaxCut.monochromaticGraph G c
  have hi (u v : V) : monoTerm G (fun _ ↦ 1) c u v = if H.Adj u v then (1 : ℝ) else 0 := by
    by_cases he : G.Adj u v <;> by_cases hc : c u = c v <;>
      simp [H, monoTerm, edgeTerm, Erdos.P23.MaxCut.monochromaticGraph_adj, he, hc]
  have hrow (u : V) : (∑ v, monoTerm G (fun _ ↦ 1) c u v) = (H.degree u : ℝ) := by
    have hn : H.neighborFinset u = univ.filter (fun v ↦ H.Adj u v) := by
      ext v
      simp
    rw [← H.card_neighborFinset_eq_degree, hn, card_eq_sum_ones]
    simp only [Nat.cast_sum, sum_filter, hi]
    apply sum_congr rfl
    intro v _
    by_cases hv : H.Adj u v <;> simp [hv]
  simp only [orderedMono, hrow, ← Nat.cast_sum]
  rw [H.sum_degrees_eq_twice_card_edges]
  simp only [Nat.cast_mul, Nat.cast_ofNat, Erdos.P23.MaxCut.edgeCount_eq_card_edgeFinset]
  rfl

/-- An edgewise five-cut identity remains valid for arbitrary vertex weights. -/
theorem sum_five_cuts (G : SimpleGraph V) (a : V → ℝ) (cuts : Fin 5 → V → Bool)
    (hc : ∀ u v, G.Adj u v →
      (∑ i, if cuts i u = cuts i v then (1 : ℝ) else 0) = 1) :
    (∑ i, orderedMono G a (cuts i)) = orderedEdges G a := by
  have hi (u v : V) : (∑ i, monoTerm G a (cuts i) u v) = edgeTerm G a u v := by
    by_cases h : G.Adj u v
    · calc
        _ = (∑ i, if cuts i u = cuts i v then (1 : ℝ) else 0) * edgeTerm G a u v := by
          rw [sum_mul]
          apply sum_congr rfl
          intro i _
          by_cases hcol : cuts i u = cuts i v <;> simp [monoTerm, hcol]
        _ = _ := by rw [hc u v h, one_mul]
    · simp [monoTerm, edgeTerm, h]
  simp only [orderedMono, orderedEdges]
  rw [sum_comm]
  apply sum_congr rfl
  intro u _
  rw [sum_comm]
  simp only [hi]

omit [Fintype V] in
theorem edgeTerm_symm (G : SimpleGraph V) (a : V → ℝ) (u v : V) :
    edgeTerm G a u v = edgeTerm G a v u := by
  simp only [edgeTerm, G.adj_comm, mul_comm]

theorem row_sum (G : SimpleGraph V) (a : V → ℝ) (u : V) :
    (∑ v, edgeTerm G a u v) = a u * degree G a u := by
  simp only [degree, mul_sum]
  apply sum_congr rfl
  intro v _
  by_cases h : G.Adj u v <;> simp [edgeTerm, h]

theorem orderedEdges_eq (G : SimpleGraph V) (a : V → ℝ) :
    orderedEdges G a = ∑ u, a u * degree G a u := by
  simp only [orderedEdges, row_sum]

omit [Fintype V] in
theorem monoTerm_neighborhood (G : SimpleGraph V)
    (ht : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (a : V → ℝ) (r u v : V) :
    monoTerm G a (neighborhood G r) u v =
      edgeTerm G a u v - (if G.Adj r u then edgeTerm G a u v else 0) -
        (if G.Adj r v then edgeTerm G a u v else 0) := by
  by_cases huv : G.Adj u v
  · by_cases hru : G.Adj r u
    · have hrv := ht r u v huv hru
      simp [monoTerm, neighborhood, edgeTerm, huv, hru, hrv]
    · by_cases hrv : G.Adj r v <;>
        simp [monoTerm, neighborhood, edgeTerm, huv, hru, hrv]
  · simp [monoTerm, edgeTerm, huv]

theorem orderedMono_neighborhood (G : SimpleGraph V)
    (ht : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (a : V → ℝ) (r : V) :
    orderedMono G a (neighborhood G r) = orderedEdges G a -
      2 * ∑ u, if G.Adj r u then a u * degree G a u else 0 := by
  have hl : (∑ u, ∑ v, if G.Adj r u then edgeTerm G a u v else 0) =
      ∑ u, if G.Adj r u then a u * degree G a u else 0 := by
    apply sum_congr rfl
    intro u _
    by_cases h : G.Adj r u <;> simp [h, row_sum]
  have hr : (∑ u, ∑ v, if G.Adj r v then edgeTerm G a u v else 0) =
      ∑ u, if G.Adj r u then a u * degree G a u else 0 := by
    rw [sum_comm]
    simpa only [edgeTerm_symm G a] using hl
  simp only [orderedMono, monoTerm_neighborhood G ht, sum_sub_distrib, hl, hr,
    orderedEdges]
  ring

theorem weighted_neighborhood_identity (G : SimpleGraph V)
    (ht : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (a : V → ℝ) :
    (∑ r, a r * orderedMono G a (neighborhood G r)) =
      mass a * orderedEdges G a - 2 * ∑ u, a u * degree G a u ^ 2 := by
  have hi (u : V) : (∑ r, a r * (if G.Adj r u then a u * degree G a u else 0)) =
      a u * degree G a u ^ 2 := by
    calc
      _ = (a u * degree G a u) * ∑ r, if G.Adj u r then a r else 0 := by
        rw [mul_sum]
        apply sum_congr rfl
        intro r _
        by_cases h : G.Adj r u <;> simp [G.adj_comm u r, h, mul_comm]
      _ = _ := by rw [← degree]; ring
  have hd : (∑ r, a r * (∑ u, if G.Adj r u then a u * degree G a u else 0)) =
      ∑ u, a u * degree G a u ^ 2 := by
    simp only [mul_sum]
    rw [sum_comm]
    simp only [hi]
  calc
    _ = ∑ r, (a r * orderedEdges G a -
        2 * (a r * (∑ u, if G.Adj r u then a u * degree G a u else 0))) := by
      apply sum_congr rfl
      intro r _
      rw [orderedMono_neighborhood G ht]
      ring
    _ = mass a * orderedEdges G a -
        2 * (∑ r, a r * (∑ u, if G.Adj r u then a u * degree G a u else 0)) := by
      simp only [sum_sub_distrib, ← sum_mul, ← mul_sum, mass]
    _ = _ := by rw [hd]

theorem weighted_degree_cauchy (G : SimpleGraph V) (a : V → ℝ)
    (ha : ∀ u, 0 ≤ a u) :
    orderedEdges G a ^ 2 ≤ mass a * ∑ u, a u * degree G a u ^ 2 := by
  rw [orderedEdges_eq]
  exact sum_sq_le_sum_mul_sum_of_sq_eq_mul univ
    (fun u _ ↦ ha u) (fun u _ ↦ mul_nonneg (ha u) (sq_nonneg _))
    (fun u _ ↦ by ring)

theorem weighted_minimum (a f : V → ℝ) (ha : ∀ u, 0 ≤ a u)
    (hA : 0 < mass a) : ∃ r, mass a * f r ≤ ∑ u, a u * f u := by
  by_contra h
  push_neg at h
  have hp : ∃ r, 0 < a r := by
    by_contra hn
    push_neg at hn
    have hz : mass a ≤ 0 := sum_nonpos (fun u _ ↦ hn u)
    linarith
  obtain ⟨r, hr⟩ := hp
  have hs : (∑ u, a u * (∑ v, a v * f v)) < ∑ u, a u * (mass a * f u) := by
    apply sum_lt_sum
    · intro u _
      exact mul_le_mul_of_nonneg_left (h u).le (ha u)
    · exact ⟨r, mem_univ r, mul_lt_mul_of_pos_left (h r) hr⟩
  have hid : (∑ u, a u * (mass a * f u)) = mass a * ∑ u, a u * f u := by
    rw [mul_sum]
    apply sum_congr rfl
    intro u _
    ring
  rw [hid, ← sum_mul] at hs
  exact (lt_irrefl _ hs)

/-- The classical weighted neighborhood estimate, without division. -/
theorem exists_neighborhood_bound (G : SimpleGraph V)
    (ht : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (a : V → ℝ) (ha : ∀ u, 0 ≤ a u) (hA : 0 < mass a) :
    ∃ r, mass a ^ 2 * orderedMono G a (neighborhood G r) ≤
      mass a ^ 2 * orderedEdges G a - 2 * orderedEdges G a ^ 2 := by
  obtain ⟨r, hr⟩ := weighted_minimum a (fun r ↦ orderedMono G a (neighborhood G r)) ha hA
  rw [weighted_neighborhood_identity G ht] at hr
  have hc := weighted_degree_cauchy G a ha
  have hm := mul_le_mul_of_nonneg_left hr hA.le
  exact ⟨r, by nlinarith⟩

/-- Five cuts with total monochromatic mass at most the edge mass,
combined with all neighborhood cuts, give the sharp square bound. -/
theorem five_cuts_and_neighborhoods (G : SimpleGraph V)
    (ht : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v)
    (a : V → ℝ) (ha : ∀ u, 0 ≤ a u) (cuts : Fin 5 → V → Bool)
    (hcuts : (∑ i, orderedMono G a (cuts i)) ≤ orderedEdges G a) :
    ∃ c : V → Bool, ((∃ i, c = cuts i) ∨ (∃ r, c = neighborhood G r)) ∧
      25 * orderedMono G a c ≤ 2 * mass a ^ 2 := by
  by_cases hlow : 5 * orderedEdges G a ≤ 2 * mass a ^ 2
  · have hs : (∑ i, orderedMono G a (cuts i)) ≤ ∑ _ : Fin 5, (2 * mass a ^ 2 / 25) := by
      simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
      linarith
    obtain ⟨i, _, hi⟩ := exists_le_of_sum_le (s := (univ : Finset (Fin 5)))
      univ_nonempty hs
    exact ⟨cuts i, Or.inl ⟨i, rfl⟩, by linarith⟩
  · have hA : 0 < mass a := by
      have hnonneg : 0 ≤ mass a := sum_nonneg (fun u _ ↦ ha u)
      by_contra hn
      have hz : mass a = 0 := by linarith
      have haz : ∀ u, a u = 0 := by
        intro u
        have hu : a u ≤ mass a := single_le_sum (fun v _ ↦ ha v) (mem_univ u)
        linarith [ha u]
      have he : orderedEdges G a = 0 := by simp [orderedEdges, edgeTerm, haz]
      simp [he, hz] at hlow
    obtain ⟨r, hr⟩ := exists_neighborhood_bound G ht a ha hA
    have hquad : 0 ≤ (5 * orderedEdges G a - 2 * mass a ^ 2) *
        (10 * orderedEdges G a - mass a ^ 2) :=
      mul_nonneg (by linarith) (by nlinarith [sq_nonneg (mass a)])
    have hAsq : 0 < mass a ^ 2 := sq_pos_of_pos hA
    have hbound : 25 * orderedMono G a (neighborhood G r) ≤ 2 * mass a ^ 2 := by
      nlinarith
    exact ⟨neighborhood G r, Or.inr ⟨r, rfl⟩, hbound⟩

end
end Erdos.P23.WeightedNeighborhood
