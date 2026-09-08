import P23CycleBackground
import P23CycleBackgroundStatement

/-! Exact bridge to the public definitions. Every imported research proof is
preserved. This module proves the public statement from its weight assumptions. -/
set_option autoImplicit false
namespace Erdos23
open Finset
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.CycleBackground Erdos.P23.CycleBackgroundData
noncomputable section
open scoped Classical

theorem clebschGraph_eq : clebschGraph = clebsch := by
  ext u v
  by_cases huv : u=v
  · subst v
    simp [clebschGraph, clebsch]
  · simp [clebschGraph, clebsch, SimpleGraph.fromRel_adj, huv, Nat.xor_comm]

theorem clebschMycielski_eq : clebschMycielski = myc clebsch := by
  have hadj : clebschMycielskiAdj = (myc clebsch).Adj := by
    funext u v
    cases u <;> cases v <;> simp [clebschMycielskiAdj, myc, mycAdj, clebschGraph_eq]
  ext u v
  simp only [clebschMycielski, hadj, SimpleGraph.fromRel_adj, (myc clebsch).adj_comm v u, or_self]
  exact ⟨And.right,fun h ↦ ⟨h.ne,h⟩⟩

theorem cycleBackgroundWeight_eq (r h z : ℝ) (b : Fin 16 → ℝ) :
    cycleBackgroundWeight r h z b = weights (original r h) b z := by
  funext x
  cases x with
  | none => rfl
  | some p =>
    rcases p with ⟨v,q⟩
    cases q
    · simp [cycleBackgroundWeight, weights, original, cycleIndicator]
    · rfl

theorem original_mass (r h : ℝ) : mass (original r h) = 16*r+5*h := by
  have hi : (∑ v, cycleIndicator v)=5 := by decide +kernel
  have hc : (∑ v, (cycleIndicator v : ℝ))=5 := by exact_mod_cast hi
  simp only [mass, original, sum_add_distrib, ← mul_sum, hc, sum_const, card_univ,
    Fintype.card_fin, nsmul_eq_mul]
  ring

/-- The precise public statement, including every nonnegative real parameter
and unrestricted nonnegative twins. Full Problem 23 remains open. -/
theorem cycle_background_bound :
    ∀ (r h z : ℝ) (b : Fin 16 → ℝ), 0 ≤ r → 0 ≤ h → 0 ≤ z →
      (∀ v, 0 ≤ b v) → ∃ c : Option (Fin 16 × Bool) → Bool,
        (25 / 2 : ℝ) * (∑ u, ∑ v,
          if clebschMycielski.Adj u v ∧ c u = c v then
            cycleBackgroundWeight r h z b u * cycleBackgroundWeight r h z b v else 0) ≤
          (16 * r + 5 * h + (∑ v, b v) + z) ^ 2 := by
  intro r h z b hr hh hz hb
  obtain ⟨c,hc⟩ := all_parameters_graph r h z hr hh hz b hb
  refine ⟨c,?_⟩
  rw [clebschMycielski_eq, cycleBackgroundWeight_eq]
  have hm := original_mass r h
  rw [hm] at hc
  have hterm (u v : Option (Fin 16 × Bool)) :
      monoTerm (myc clebsch) (weights (original r h) b z) c u v =
        (if (myc clebsch).Adj u v ∧ c u = c v then
          weights (original r h) b z u * weights (original r h) b z v else 0) := by
    by_cases he : (myc clebsch).Adj u v <;> by_cases hcol : c u = c v <;>
      simp [monoTerm, edgeTerm, he, hcol]
  simp only [cost, orderedMono, hterm, mass] at hc
  convert hc using 1
  ring_nf

end
end Erdos23
