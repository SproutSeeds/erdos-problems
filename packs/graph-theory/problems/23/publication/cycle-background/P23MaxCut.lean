import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.ConcreteColorings
import Mathlib.Combinatorics.SimpleGraph.Connectivity.WalkCounting
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Tactic

/-!
# Maximum-cut bookkeeping for Erdős Problem 23

This file gives an explicit finite-graph model of a two-colouring, its
crossing and monochromatic edge graphs, and the elementary sparsity bound
used to calibrate the bicyclic `Gamma` result.  It contains no custom axioms
and no `sorry` declarations.
-/

namespace Erdos.P23.MaxCut

open Finset
open SimpleGraph

variable {V : Type*}

/-- The spanning graph formed by edges whose endpoints receive different colours. -/
def crossingGraph (G : SimpleGraph V) (colour : V → Bool) : SimpleGraph V where
  Adj u v := G.Adj u v ∧ colour u ≠ colour v
  symm _ _ h := ⟨G.symm h.1, h.2.symm⟩
  loopless _ h := h.2 rfl

/-- The spanning graph formed by edges whose endpoints receive the same colour. -/
def monochromaticGraph (G : SimpleGraph V) (colour : V → Bool) : SimpleGraph V where
  Adj u v := G.Adj u v ∧ colour u = colour v
  symm _ _ h := ⟨G.symm h.1, h.2.symm⟩
  loopless u h := G.loopless u h.1

instance crossingGraphDecidableAdj (G : SimpleGraph V) [DecidableRel G.Adj]
    (colour : V → Bool) : DecidableRel (crossingGraph G colour).Adj := by
  intro u v
  change Decidable (G.Adj u v ∧ colour u ≠ colour v)
  infer_instance

instance monochromaticGraphDecidableAdj (G : SimpleGraph V) [DecidableRel G.Adj]
    (colour : V → Bool) : DecidableRel (monochromaticGraph G colour).Adj := by
  intro u v
  change Decidable (G.Adj u v ∧ colour u = colour v)
  infer_instance

@[simp]
theorem crossingGraph_adj (G : SimpleGraph V) (colour : V → Bool) (u v : V) :
    (crossingGraph G colour).Adj u v ↔ G.Adj u v ∧ colour u ≠ colour v :=
  Iff.rfl

@[simp]
theorem monochromaticGraph_adj (G : SimpleGraph V) (colour : V → Bool) (u v : V) :
    (monochromaticGraph G colour).Adj u v ↔ G.Adj u v ∧ colour u = colour v :=
  Iff.rfl

/-- The displayed Boolean cut is a proper two-colouring of its crossing graph. -/
def crossingColoring (G : SimpleGraph V) (colour : V → Bool) :
    (crossingGraph G colour).Coloring Bool :=
  SimpleGraph.Coloring.mk colour fun h ↦ h.2

/-- In a connected crossing graph of a triangle-free graph, every monochromatic
edge has even supply distance at least four. -/
theorem four_le_dist_of_monochromatic [DecidableEq V]
    (G : SimpleGraph V) (colour : V → Bool)
    (htriangle : G.CliqueFree 3)
    (hconnected : (crossingGraph G colour).Connected)
    {u v : V} (hmono : (monochromaticGraph G colour).Adj u v) :
    4 ≤ (crossingGraph G colour).dist u v := by
  let B := crossingGraph G colour
  have hne : u ≠ v := G.ne_of_adj hmono.1
  have hnotAdj : ¬B.Adj u v := by
    intro hcross
    exact hcross.2 hmono.2
  have htwo : B.dist u v ≠ 2 := by
    intro hdist
    obtain ⟨p, hp⟩ := hconnected.exists_walk_length_eq_dist u v
    have pTwo : {q : B.Walk u v // q.length = 2} :=
      ⟨p, hp.trans hdist⟩
    let w : B.commonNeighbors u v :=
      B.walkLengthTwoEquivCommonNeighbors u v pTwo
    have hut : G.Adj u w := w.prop.1.1
    have hvt : G.Adj v w := w.prop.2.1
    exact htriangle {u, v, (w : V)}
      (SimpleGraph.is3Clique_triple_iff.mpr ⟨hmono.1, hut, hvt⟩)
  obtain ⟨p, hp⟩ := hconnected.exists_walk_length_eq_dist u v
  have hevenWalk : Even p.length :=
    ((crossingColoring G colour).even_length_iff_congr p).mpr (by
      simpa [crossingColoring] using hmono.2)
  have hevenDist : Even (B.dist u v) := by
    simpa [hp] using hevenWalk
  have hone : 1 < B.dist u v :=
    hconnected.one_lt_dist_of_ne_of_not_adj hne hnotAdj
  have hmod : B.dist u v % 2 = 0 := Nat.even_iff.mp hevenDist
  dsimp [B] at htwo hone hmod ⊢
  omega

/-- The number of edges of a graph, expressed without choosing a `Fintype` instance
for the edge subtype. -/
noncomputable def edgeCount (H : SimpleGraph V) : ℕ := H.edgeSet.ncard

theorem edgeCount_eq_card_edgeFinset [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) [DecidableRel H.Adj] :
    edgeCount H = #H.edgeFinset := by
  simp [edgeCount, Set.ncard_eq_toFinset_card']

/-- A colouring is maximum when no other two-colouring has more crossing edges. -/
def IsMaximumCut [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool) : Prop :=
  ∀ other : V → Bool,
    edgeCount (crossingGraph G other) ≤ edgeCount (crossingGraph G colour)

/-- Every finite simple graph admits a maximum Boolean cut. -/
theorem exists_isMaximumCut [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] :
    ∃ colour : V → Bool, IsMaximumCut G colour := by
  classical
  obtain ⟨colour, -, hcolour⟩ := Finset.exists_max_image
    (Finset.univ : Finset (V → Bool))
    (fun c ↦ edgeCount (crossingGraph G c))
    (by simp)
  exact ⟨colour, fun other ↦ hcolour other (by simp)⟩

/-- Flip exactly one vertex of a Boolean colouring. -/
def flipAt [DecidableEq V] (colour : V → Bool) (v : V) : V → Bool :=
  fun w ↦ if w = v then !(colour w) else colour w

/-- Flip every vertex in a finite set. -/
def flipSet [DecidableEq V] (colour : V → Bool) (S : Finset V) : V → Bool :=
  fun v ↦ if v ∈ S then !(colour v) else colour v

@[simp]
theorem flipAt_self [DecidableEq V] (colour : V → Bool) (v : V) :
    flipAt colour v v = !(colour v) := by
  simp [flipAt]

@[simp]
theorem flipAt_of_ne [DecidableEq V] (colour : V → Bool) {v w : V} (h : w ≠ v) :
    flipAt colour v w = colour w := by
  simp [flipAt, h]

/-- The edges of `H` crossing the vertex cut generated by `S`. -/
def cutGraph [Fintype V] [DecidableEq V] (H : SimpleGraph V) (S : Finset V) :
    SimpleGraph V :=
  H.between (S : Set V) (Sᶜ : Set V)

instance cutGraphDecidableAdj [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) [DecidableRel H.Adj] (S : Finset V) :
    DecidableRel (cutGraph H S).Adj := by
  unfold cutGraph
  infer_instance

@[simp]
theorem cutGraph_adj [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) (S : Finset V) (u v : V) :
    (cutGraph H S).Adj u v ↔
      H.Adj u v ∧ (u ∈ S ∧ v ∉ S ∨ u ∉ S ∧ v ∈ S) := by
  simp [cutGraph, SimpleGraph.between_adj]

theorem cutGraph_le [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) (S : Finset V) : cutGraph H S ≤ H :=
  SimpleGraph.between_le

/-- Flipping a set keeps the old crossing edges outside its boundary and swaps the
monochromatic boundary edges into the cut. -/
theorem crossingGraph_flipSet [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) (colour : V → Bool) (S : Finset V) :
    crossingGraph G (flipSet colour S) =
      (crossingGraph G colour \ cutGraph (crossingGraph G colour) S) ⊔
        cutGraph (monochromaticGraph G colour) S := by
  ext u v
  by_cases hu : u ∈ S <;> by_cases hv : v ∈ S <;>
    cases hcu : colour u <;> cases hcv : colour v <;>
      simp [crossingGraph, monochromaticGraph, cutGraph, flipSet,
        SimpleGraph.between_adj, hu, hv, hcu, hcv]

theorem crossingGraph_disjoint_monochromaticGraph
    (G : SimpleGraph V) (colour : V → Bool) :
    Disjoint (crossingGraph G colour) (monochromaticGraph G colour) := by
  rw [disjoint_iff]
  ext u v
  simp only [SimpleGraph.inf_adj, crossingGraph_adj, monochromaticGraph_adj,
    SimpleGraph.bot_adj, iff_false, not_and]
  tauto

theorem crossingGraph_sup_monochromaticGraph
    (G : SimpleGraph V) (colour : V → Bool) :
    crossingGraph G colour ⊔ monochromaticGraph G colour = G := by
  ext u v
  simp only [SimpleGraph.sup_adj, crossingGraph_adj, monochromaticGraph_adj]
  constructor
  · tauto
  · intro hadj
    by_cases h : colour u = colour v
    · exact Or.inr ⟨hadj, h⟩
    · exact Or.inl ⟨hadj, h⟩

theorem crossingGraph_isBipartite (G : SimpleGraph V) (colour : V → Bool) :
    (crossingGraph G colour).IsBipartite := by
  exact ⟨(crossingGraph G colour).recolorOfEquiv finTwoEquiv.symm
    (crossingColoring G colour)⟩

theorem edgeCount_mono [Finite V] {H K : SimpleGraph V} (h : H ≤ K) :
    edgeCount H ≤ edgeCount K := by
  apply Set.ncard_le_ncard (SimpleGraph.edgeSet_mono h)

theorem edgeCount_crossing_add_monochromatic [Finite V]
    (G : SimpleGraph V) (colour : V → Bool) :
    edgeCount (crossingGraph G colour) + edgeCount (monochromaticGraph G colour) =
      edgeCount G := by
  have hdisjoint := crossingGraph_disjoint_monochromaticGraph G colour
  have hsup := crossingGraph_sup_monochromaticGraph G colour
  calc
    edgeCount (crossingGraph G colour) + edgeCount (monochromaticGraph G colour) =
        edgeCount (crossingGraph G colour ⊔ monochromaticGraph G colour) := by
      simpa only [edgeCount, SimpleGraph.edgeSet_sup] using
        (Set.ncard_union_eq (SimpleGraph.disjoint_edgeSet.mpr hdisjoint)).symm
    _ = edgeCount G := congrArg edgeCount hsup

/-- The noncrossing edges of a maximum cut are a minimum-size bipartizing
deletion: every bipartite spanning subgraph of `G` omits at least as many
edges. -/
theorem IsMaximumCut.monochromatic_minimal [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour)
    (H : SimpleGraph V) (hHG : H ≤ G) (hH : H.IsBipartite) :
    edgeCount (monochromaticGraph G colour) ≤ edgeCount G - edgeCount H := by
  classical
  let cFin : H.Coloring (Fin 2) := Classical.choice hH
  let cBool : H.Coloring Bool := H.recolorOfEquiv finTwoEquiv cFin
  let other : V → Bool := cBool
  have hsub : H ≤ crossingGraph G other := by
    intro u v hadj
    exact ⟨hHG hadj, cBool.valid hadj⟩
  have hHleOther : edgeCount H ≤ edgeCount (crossingGraph G other) :=
    edgeCount_mono hsub
  have hOtherLeMax :
      edgeCount (crossingGraph G other) ≤ edgeCount (crossingGraph G colour) :=
    hmax other
  have hdecomp := edgeCount_crossing_add_monochromatic G colour
  omega

theorem crossingGraph_delete_flipAt [DecidableEq V]
    (G : SimpleGraph V) (colour : V → Bool) (v : V) :
    (crossingGraph G (flipAt colour v)).deleteIncidenceSet v =
      (crossingGraph G colour).deleteIncidenceSet v := by
  ext x y
  by_cases hx : x = v <;> by_cases hy : y = v <;>
    simp [deleteIncidenceSet_adj, crossingGraph, flipAt, hx, hy]

theorem crossingDegree_flipAt [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool) (v : V) :
    (crossingGraph G (flipAt colour v)).degree v =
      (monochromaticGraph G colour).degree v := by
  classical
  rw [← card_neighborFinset_eq_degree, ← card_neighborFinset_eq_degree]
  congr 1
  ext w
  by_cases hw : w = v
  · subst w
    simp
  · cases hcv : colour v <;> cases hcw : colour w <;>
      simp [crossingGraph, monochromaticGraph, flipAt, hw, hcv, hcw]

theorem monochromaticDegree_flipAt [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool) (v : V) :
    (monochromaticGraph G (flipAt colour v)).degree v =
      (crossingGraph G colour).degree v := by
  classical
  rw [← card_neighborFinset_eq_degree, ← card_neighborFinset_eq_degree]
  congr 1
  ext w
  by_cases hw : w = v
  · subst w
    simp
  · cases hcv : colour v <;> cases hcw : colour w <;>
      simp [crossingGraph, monochromaticGraph, flipAt, hw, hcv, hcw]

private theorem card_edges_eq_delete_add_degree [Fintype V] [DecidableEq V]
    (H : SimpleGraph V) [DecidableRel H.Adj] (v : V) :
    #H.edgeFinset = #(H.deleteIncidenceSet v).edgeFinset + H.degree v := by
  have hdelete := H.card_edgeFinset_deleteIncidenceSet v
  have hdegree := H.degree_le_card_edgeFinset (v := v)
  omega

/-- Every globally maximum cut is locally maximum at each vertex. -/
theorem IsMaximumCut.local_degree [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour) (v : V) :
    (monochromaticGraph G colour).degree v ≤ (crossingGraph G colour).degree v := by
  classical
  let flipped := flipAt colour v
  have hmaxFlip := hmax flipped
  have hmaxFlip' :
      #(crossingGraph G flipped).edgeFinset ≤
        #(crossingGraph G colour).edgeFinset := by
    simpa [edgeCount, Set.ncard_eq_toFinset_card'] using hmaxFlip
  have hcurrent := card_edges_eq_delete_add_degree (crossingGraph G colour) v
  have hflipped := card_edges_eq_delete_add_degree (crossingGraph G flipped) v
  have hdelete := crossingGraph_delete_flipAt G colour v
  have hdegree := crossingDegree_flipAt G colour v
  dsimp [flipped] at hmaxFlip' hflipped hdelete hdegree
  have hdeleteCard :
      #((crossingGraph G (flipAt colour v)).deleteIncidenceSet v).edgeFinset =
        #((crossingGraph G colour).deleteIncidenceSet v).edgeFinset := by
    simpa only [SimpleGraph.edgeFinset_card, Nat.card_eq_fintype_card] using
      congrArg (fun H : SimpleGraph V ↦ Nat.card H.edgeSet) hdelete
  rw [hdeleteCard, hdegree] at hflipped
  omega

/-- Maximum-cut optimality is exactly the unit cut condition needed by the
multiflow argument: across every vertex cut, monochromatic demand edges are
no more numerous than crossing supply edges. -/
theorem IsMaximumCut.cut_condition [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour) (S : Finset V) :
    edgeCount (cutGraph (monochromaticGraph G colour) S) ≤
      edgeCount (cutGraph (crossingGraph G colour) S) := by
  classical
  let B := crossingGraph G colour
  let M := monochromaticGraph G colour
  let Bcut := cutGraph B S
  let Mcut := cutGraph M S
  have hBM : Disjoint B M := by
    exact crossingGraph_disjoint_monochromaticGraph G colour
  have hpiecesGraph : Disjoint (B \ Bcut) Mcut :=
    Disjoint.mono sdiff_le (cutGraph_le M S) hBM
  have hpieces : Disjoint (B \ Bcut).edgeSet Mcut.edgeSet :=
    SimpleGraph.disjoint_edgeSet.mpr hpiecesGraph
  have hBcut : Bcut.edgeSet ⊆ B.edgeSet :=
    SimpleGraph.edgeSet_mono (cutGraph_le B S)
  have hflip := congrArg edgeCount (crossingGraph_flipSet G colour S)
  have hmaxFlip := hmax (flipSet colour S)
  dsimp [B, M, Bcut, Mcut] at hflip hmaxFlip hpieces hBcut ⊢
  simp only [edgeCount] at hmaxFlip ⊢
  simp only [edgeCount, SimpleGraph.edgeSet_sup, SimpleGraph.edgeSet_sdiff] at hflip
  simp only [SimpleGraph.edgeSet_sdiff] at hpieces
  rw [Set.ncard_union_eq hpieces,
    Set.ncard_diff hBcut (by toFinite_tac)] at hflip
  omega

theorem IsMaximumCut.cut_condition_card [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour) (S : Finset V) :
    #(cutGraph (monochromaticGraph G colour) S).edgeFinset ≤
      #(cutGraph (crossingGraph G colour) S).edgeFinset := by
  simpa only [edgeCount_eq_card_edgeFinset] using hmax.cut_condition G colour S

/-- A monochromatic edge of a maximum Boolean cut cannot join two distinct
components of the crossing graph.  Flipping the entire component of one
endpoint would otherwise gain that edge while losing no crossing edge. -/
theorem IsMaximumCut.reachable_of_monochromatic_adj
    [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour) {u v : V}
    (huv : (monochromaticGraph G colour).Adj u v) :
    (crossingGraph G colour).Reachable u v := by
  classical
  let B := crossingGraph G colour
  let M := monochromaticGraph G colour
  by_contra hnotReachable
  let S : Finset V := Finset.univ.filter fun w ↦ B.Reachable u w
  have huS : u ∈ S := by simp [S]
  have hvS : v ∉ S := by simpa [S] using hnotReachable
  have hBcut : cutGraph B S = ⊥ := by
    ext x y
    simp only [cutGraph_adj, SimpleGraph.bot_adj, iff_false]
    rintro ⟨hxy, hseparates⟩
    rcases hseparates with ⟨hxS, hyS⟩ | ⟨hxS, hyS⟩
    · have hux : B.Reachable u x := by simpa [S] using hxS
      have huy : B.Reachable u y := hux.trans hxy.reachable
      exact hyS (by simpa [S] using huy)
    · have huy : B.Reachable u y := by simpa [S] using hyS
      have hux : B.Reachable u x := huy.trans hxy.symm.reachable
      exact hxS (by simpa [S] using hux)
  have hMcutAdj : (cutGraph M S).Adj u v := by
    rw [cutGraph_adj]
    exact ⟨huv, Or.inl ⟨huS, hvS⟩⟩
  have hMcutPos : 0 < edgeCount (cutGraph M S) := by
    rw [edgeCount, Set.ncard_pos]
    exact ⟨s(u, v), (SimpleGraph.mem_edgeSet (cutGraph M S)).2 hMcutAdj⟩
  have hcut := hmax.cut_condition G colour S
  change edgeCount (cutGraph M S) ≤ edgeCount (cutGraph B S) at hcut
  have hBcutZero : edgeCount (cutGraph B S) = 0 := by
    rw [hBcut]
    simp [edgeCount]
  omega

/-- If the original graph is connected, every maximum Boolean cut has a
connected crossing graph.  A monochromatic edge cannot join two crossing
components: flipping one entire component would gain that edge and lose no
crossing edge. -/
theorem IsMaximumCut.crossingGraph_connected_of_connected
    [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour) (hG : G.Connected) :
    (crossingGraph G colour).Connected := by
  classical
  let B := crossingGraph G colour
  have hadjReachable : ∀ {u v : V}, G.Adj u v → B.Reachable u v := by
    intro u v huv
    by_cases hcolour : colour u = colour v
    · exact hmax.reachable_of_monochromatic_adj G colour ⟨huv, hcolour⟩
    · exact SimpleGraph.Adj.reachable (G := B) ⟨huv, hcolour⟩
  letI : Nonempty V := hG.nonempty
  constructor
  intro u v
  have hGReachable : G.Reachable u v := hG u v
  rw [G.reachable_iff_reflTransGen] at hGReachable
  induction hGReachable with
  | refl => exact SimpleGraph.Reachable.refl _
  | tail _ hadj ih => exact ih.trans (hadjReachable hadj)

/-- Summing local maximum-cut inequalities bounds all monochromatic edges by crossing edges. -/
theorem card_monochromatic_le_card_crossing [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hlocal : ∀ v,
      (monochromaticGraph G colour).degree v ≤ (crossingGraph G colour).degree v) :
    #(monochromaticGraph G colour).edgeFinset ≤ #(crossingGraph G colour).edgeFinset := by
  classical
  have hsum :
      (∑ v, (monochromaticGraph G colour).degree v) ≤
        ∑ v, (crossingGraph G colour).degree v :=
    sum_le_sum fun v _ ↦ hlocal v
  rw [SimpleGraph.sum_degrees_eq_twice_card_edges,
    SimpleGraph.sum_degrees_eq_twice_card_edges] at hsum
  omega

theorem IsMaximumCut.card_monochromatic_le_card_crossing [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (hmax : IsMaximumCut G colour) :
    #(monochromaticGraph G colour).edgeFinset ≤ #(crossingGraph G colour).edgeFinset :=
  Erdos.P23.MaxCut.card_monochromatic_le_card_crossing G colour
    (hmax.local_degree G colour)

/-- For part size at least six, a crossing graph with at most `N+1` edges already gives the
Problem 23 deletion bound by elementary maximum-cut counting. -/
theorem sparse_crossing_problem23_bound [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (n : ℕ) (hvertices : Fintype.card V = 5 * n) (hn : 6 ≤ n)
    (hmax : IsMaximumCut G colour)
    (hsparse : #(crossingGraph G colour).edgeFinset ≤ Fintype.card V + 1) :
    #(monochromaticGraph G colour).edgeFinset ≤ n ^ 2 := by
  have hmono := hmax.card_monochromatic_le_card_crossing G colour
  rw [hvertices] at hsparse
  have harith : 5 * n + 1 ≤ n ^ 2 := by nlinarith
  omega

end Erdos.P23.MaxCut
