import P23GammaCertificate

/-!
# Exact unrestricted statement for Erdős Problem 23

This file freezes the final theorem contract and proves its equivalence with
the maximum-cut formulation used by the discovery program.  It deliberately
contains no declaration asserting that the open statement is true.  The final
proof is complete only when `FullStatement` itself is proved with no additional
hypotheses.
-/

namespace Erdos.P23.Full

open Classical Finset SimpleGraph
open Erdos.P23.MaxCut

noncomputable section

/-- The exact affirmative statement of Erdős Problem 23. -/
def FullStatement : Prop :=
  ∀ (n : ℕ) (V : Type) [Fintype V], Fintype.card V = 5 * n →
    ∀ G : SimpleGraph V, G.CliqueFree 3 →
      ∃ H : SimpleGraph V,
        H ≤ G ∧ H.IsBipartite ∧ #(G.edgeFinset \ H.edgeFinset) ≤ n ^ 2

/-- The same assertion expressed through the monochromatic edges of a maximum
Boolean cut. -/
def MaximumCutStatement : Prop :=
  ∀ (n : ℕ) (V : Type) [Fintype V], Fintype.card V = 5 * n →
    ∀ G : SimpleGraph V, G.CliqueFree 3 →
      ∃ colour : V → Bool,
        IsMaximumCut G colour ∧
          #(monochromaticGraph G colour).edgeFinset ≤ n ^ 2

/-- The public deletion formulation and maximum-cut formulation are exactly
equivalent. -/
theorem fullStatement_iff_maximumCutStatement :
    FullStatement ↔ MaximumCutStatement := by
  constructor
  · intro hfull n V _inst hcard G htriangle
    classical
    obtain ⟨colour, hmax⟩ := exists_isMaximumCut G
    obtain ⟨H, hHG, hHBi, hdelete⟩ := hfull n V hcard G htriangle
    have hminimal := hmax.monochromatic_minimal G colour H hHG hHBi
    have hminimalCard :
        #(monochromaticGraph G colour).edgeFinset ≤
          #G.edgeFinset - #H.edgeFinset := by
      simpa only [edgeCount_eq_card_edgeFinset] using hminimal
    have hsubset : H.edgeFinset ⊆ G.edgeFinset :=
      SimpleGraph.edgeFinset_mono hHG
    have hdiff : #(G.edgeFinset \ H.edgeFinset) =
        #G.edgeFinset - #H.edgeFinset := Finset.card_sdiff_of_subset hsubset
    exact ⟨colour, hmax, hminimalCard.trans (by simpa [hdiff] using hdelete)⟩
  · intro hmax n V _inst hcard G htriangle
    classical
    obtain ⟨colour, _hmaximum, hmono⟩ := hmax n V hcard G htriangle
    refine ⟨crossingGraph G colour, ?_, crossingGraph_isBipartite G colour, ?_⟩
    · intro u v huv
      exact huv.1
    · rw [← Set.ncard_coe_finset]
      simp only [Finset.coe_sdiff, SimpleGraph.coe_edgeFinset]
      have hdiff :
          G.edgeSet \ (crossingGraph G colour).edgeSet =
            (monochromaticGraph G colour).edgeSet := by
        ext e
        induction e using Sym2.inductionOn with
        | _ u v =>
            simp [SimpleGraph.mem_edgeSet, crossingGraph, monochromaticGraph] ;
              tauto
      rw [hdiff, Set.ncard_eq_toFinset_card']
      exact hmono

/-- The unrestricted connected-crossing Gamma assertion that would imply the
desired bound once the component decomposition is supplied. -/
def ConnectedGammaStatement : Prop :=
  ∀ (V : Type) [Fintype V] (G : SimpleGraph V) (colour : V → Bool),
    G.CliqueFree 3 → IsMaximumCut G colour →
      (crossingGraph G colour).Connected →
        Erdos.P23.GammaCertificate.gamma
          (crossingGraph G colour) (monochromaticGraph G colour) ≤
            (Fintype.card V) ^ 2

/-- For one connected crossing graph, the Gamma statement closes the exact
`5*n` maximum-cut bound. -/
theorem maximumCut_bound_of_connectedGammaStatement
    (hGamma : ConnectedGammaStatement)
    (n : ℕ) (V : Type) [Fintype V]
    (hcard : Fintype.card V = 5 * n)
    (G : SimpleGraph V) (colour : V → Bool)
    (htriangle : G.CliqueFree 3)
    (hmax : IsMaximumCut G colour)
    (hconnected : (crossingGraph G colour).Connected) :
    #(monochromaticGraph G colour).edgeFinset ≤ n ^ 2 := by
  apply Erdos.P23.GammaCertificate.problem23_bound_of_gamma
    G colour n hcard htriangle hconnected
  exact hGamma V G colour htriangle hmax hconnected

/-- The connected-Gamma assertion closes the maximum-cut bound for every
connected input graph.  Connectivity of the displayed crossing graph is not
an extra mathematical hypothesis: it follows from global cut maximality. -/
theorem maximumCut_bound_of_connectedGammaStatement_of_connected
    (hGamma : ConnectedGammaStatement)
    (n : ℕ) (V : Type) [Fintype V]
    (hcard : Fintype.card V = 5 * n)
    (G : SimpleGraph V) (colour : V → Bool)
    (htriangle : G.CliqueFree 3)
    (hmax : IsMaximumCut G colour)
    (hG : G.Connected) :
    #(monochromaticGraph G colour).edgeFinset ≤ n ^ 2 := by
  apply maximumCut_bound_of_connectedGammaStatement
    hGamma n V hcard G colour htriangle hmax
  exact hmax.crossingGraph_connected_of_connected G colour hG

end

end Erdos.P23.Full
