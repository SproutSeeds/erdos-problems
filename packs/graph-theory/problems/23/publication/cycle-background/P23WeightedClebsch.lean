import P23WeightedNeighborhood

/-!
# A sharp weighted cut bound for the Clebsch graph and its homomorphic preimages

The Clebsch graph is the Cayley graph on four binary coordinates with
generators 1, 2, 4, 8, 15. Five parity cuts leave each edge monochromatic
exactly once. These five cuts and all neighborhood cuts give the square
bound for every nonnegative real vertex weighting. The same edgewise
certificate pulls back along any graph homomorphism into Clebsch.

This proves a subclass of Problem 23, not its unrestricted statement.
-/

set_option autoImplicit false

namespace Erdos.P23.WeightedClebsch

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood
open scoped Classical

def clebsch : SimpleGraph (Fin 16) where
  Adj u v := u.val ^^^ v.val ∈ ([1, 2, 4, 8, 15] : List ℕ)
  symm _ _ h := by simpa only [Nat.xor_comm] using h
  loopless _ := by simp

instance : DecidableRel clebsch.Adj := fun _ _ ↦ inferInstanceAs (Decidable (_ ∈ (_ : List ℕ)))

/-- Truth-table masks of the parity characters 7, 11, 13, 14, 15. -/
def cutMask (i : Fin 5) : ℕ := ![38550, 39270, 42330, 49980, 27030] i

def parityCut (i : Fin 5) (u : Fin 16) : Bool := Nat.testBit (cutMask i) u.val

set_option maxRecDepth 20000 in
theorem clebsch_no_triangle :
    ∀ r u v : Fin 16, clebsch.Adj u v → clebsch.Adj r u → ¬clebsch.Adj r v := by
  decide

theorem clebsch_triangle_free : clebsch.CliqueFree 3 := by
  intro s hs
  obtain ⟨r, u, v, hru, hrv, huv, _⟩ := is3Clique_iff.mp hs
  exact clebsch_no_triangle r u v huv hru hrv

set_option maxRecDepth 20000 in
theorem parity_edge_cover :
    ∀ u v : Fin 16, clebsch.Adj u v →
      (∑ i : Fin 5, if parityCut i u = parityCut i v then (1 : ℕ) else 0) = 1 := by
  decide

theorem parity_edge_cover_real (u v : Fin 16) (h : clebsch.Adj u v) :
    (∑ i : Fin 5, if parityCut i u = parityCut i v then (1 : ℝ) else 0) = 1 := by
  exact_mod_cast parity_edge_cover u v h

/-- Inverting the first four parity coordinates. The fifth coordinate
certifies that adjacent code words differ in exactly four positions. -/
def encodeFiveColours (b : Fin 5 → Bool) : Fin 16 :=
  let t : ℕ := ∑ i : Fin 4, if b i.castSucc then 2 ^ i.val else 0
  let parity : ℕ := (∑ i : Fin 4, if b i.castSucc then 1 else 0) % 2
  Fin.ofNat 16 (t ^^^ (if parity = 1 then 15 else 0))

set_option maxRecDepth 20000 in
theorem encodeFiveColours_edge :
    ∀ b d : Fin 5 → Bool,
      (∑ i : Fin 5, if b i = d i then (1 : ℕ) else 0) = 1 →
        clebsch.Adj (encodeFiveColours b) (encodeFiveColours d) := by
  decide

theorem parity_cost_sum (a : Fin 16 → ℝ) :
    (∑ i, orderedMono clebsch a (parityCut i)) = orderedEdges clebsch a :=
  sum_five_cuts clebsch a parityCut parity_edge_cover_real

/-- The explicit 21-cut theorem; each undirected edge has half the ordered mass. -/
theorem weighted_clebsch_menu (a : Fin 16 → ℝ) (ha : ∀ u, 0 ≤ a u) :
    ∃ c : Fin 16 → Bool,
      ((∃ i, c = parityCut i) ∨ (∃ r, c = neighborhood clebsch r)) ∧
        25 * orderedMono clebsch a c ≤ 2 * mass a ^ 2 :=
  five_cuts_and_neighborhoods clebsch clebsch_no_triangle a ha parityCut
    (parity_cost_sum a).le

theorem weighted_clebsch (a : Fin 16 → ℝ) (ha : ∀ u, 0 ≤ a u) :
    ∃ c : Fin 16 → Bool, 25 * (orderedMono clebsch a c / 2) ≤ mass a ^ 2 := by
  obtain ⟨c, _, hc⟩ := weighted_clebsch_menu a ha
  exact ⟨c, by linarith⟩

variable {V : Type} [Fintype V]

omit [Fintype V] in
/-- The exact five-cut condition characterizes the homomorphic subclass;
it cannot silently be promoted to an unrestricted triangle-free theorem. -/
theorem exact_five_cuts_iff_homomorphism (G : SimpleGraph V) :
    (∃ cuts : Fin 5 → V → Bool, ∀ u v, G.Adj u v →
      (∑ i : Fin 5, if cuts i u = cuts i v then (1 : ℕ) else 0) = 1) ↔
    (∃ f : V → Fin 16, ∀ u v, G.Adj u v → clebsch.Adj (f u) (f v)) := by
  constructor
  · rintro ⟨cuts, hc⟩
    exact ⟨fun u ↦ encodeFiveColours (fun i ↦ cuts i u),
      fun u v huv ↦ encodeFiveColours_edge _ _ (hc u v huv)⟩
  · rintro ⟨f, hf⟩
    exact ⟨fun i u ↦ parityCut i (f u), fun u v huv ↦ parity_edge_cover _ _ (hf u v huv)⟩

/-- Pullback gives an arbitrary-order subclass, including every subgraph of
every Clebsch blowup. The homomorphism hypothesis is essential. -/
theorem weighted_homomorphic_bound (G : SimpleGraph V) (f : V → Fin 16)
    (hf : ∀ u v, G.Adj u v → clebsch.Adj (f u) (f v))
    (a : V → ℝ) (ha : ∀ u, 0 ≤ a u) :
    ∃ c : V → Bool, 25 * (orderedMono G a c / 2) ≤ mass a ^ 2 := by
  have ht : ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v := by
    intro r u v huv hru hrv
    exact clebsch_no_triangle (f r) (f u) (f v) (hf u v huv) (hf r u hru) (hf r v hrv)
  let cuts : Fin 5 → V → Bool := fun i u ↦ parityCut i (f u)
  have hc : (∑ i, orderedMono G a (cuts i)) = orderedEdges G a := by
    apply sum_five_cuts
    intro u v huv
    exact parity_edge_cover_real (f u) (f v) (hf u v huv)
  obtain ⟨c, _, hbound⟩ := five_cuts_and_neighborhoods G ht a ha cuts hc.le
  exact ⟨c, by linarith⟩

/-- The exact Problem 23 deletion conclusion for the homomorphic subclass. -/
theorem problem23_of_clebsch_homomorphism (n : ℕ) (hcard : Fintype.card V = 5 * n)
    (G : SimpleGraph V) (f : V → Fin 16)
    (hf : ∀ u v, G.Adj u v → clebsch.Adj (f u) (f v)) :
    ∃ H : SimpleGraph V, H ≤ G ∧ H.IsBipartite ∧ #(G.edgeFinset \ H.edgeFinset) ≤ n ^ 2 := by
  classical
  obtain ⟨c, hc⟩ := weighted_homomorphic_bound G f hf (fun _ ↦ 1) (fun _ ↦ by norm_num)
  rw [orderedMono_one] at hc
  simp only [mass, sum_const, card_univ, nsmul_eq_mul, mul_one, hcard,
    Nat.cast_mul, Nat.cast_ofNat] at hc
  have hreal : (Erdos.P23.MaxCut.edgeCount (Erdos.P23.MaxCut.monochromaticGraph G c) : ℝ) ≤ (n : ℝ) ^ 2 := by
    nlinarith
  have hnat : Erdos.P23.MaxCut.edgeCount (Erdos.P23.MaxCut.monochromaticGraph G c) ≤ n ^ 2 := by
    exact_mod_cast hreal
  refine ⟨Erdos.P23.MaxCut.crossingGraph G c, (fun _ _ h ↦ h.1),
    Erdos.P23.MaxCut.crossingGraph_isBipartite G c, ?_⟩
  rw [← Set.ncard_coe_finset]
  simp only [coe_sdiff, SimpleGraph.coe_edgeFinset]
  have hdiff : G.edgeSet \ (Erdos.P23.MaxCut.crossingGraph G c).edgeSet =
      (Erdos.P23.MaxCut.monochromaticGraph G c).edgeSet := by
    ext e
    induction e using Sym2.inductionOn with
    | _ u v =>
      simp only [Set.mem_diff, SimpleGraph.mem_edgeSet,
        Erdos.P23.MaxCut.crossingGraph_adj, Erdos.P23.MaxCut.monochromaticGraph_adj]
      tauto
  rw [hdiff]
  exact hnat

end Erdos.P23.WeightedClebsch
