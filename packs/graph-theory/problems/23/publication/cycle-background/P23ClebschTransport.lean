import P23QuadraticCutCertificate
import P23MycielskiSupport

/-! Small exact edge-normalizing maps and nonnegative weight transport. -/

set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 5000000

namespace Erdos.P23.ClebschTransport

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.QuadraticCutCertificate

def axisSwap (i : Fin 5) (v : Fin 16) : Fin 16 :=
  ![![0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
    ![0, 2, 1, 3, 4, 6, 5, 7, 8, 10, 9, 11, 12, 14, 13, 15],
    ![0, 4, 2, 6, 1, 5, 3, 7, 8, 12, 10, 14, 9, 13, 11, 15],
    ![0, 8, 2, 10, 4, 12, 6, 14, 1, 9, 3, 11, 5, 13, 7, 15],
    ![0, 15, 2, 13, 4, 11, 6, 9, 8, 7, 10, 5, 12, 3, 14, 1]] i v

def translate (r v : Fin 16) : Fin 16 := Fin.ofNat 16 (v.val ^^^ r.val)

def edgeType (r s : Fin 16) : Fin 5 :=
  let d := r.val ^^^ s.val
  if d = 2 then 1 else if d = 4 then 2 else if d = 8 then 3 else if d = 15 then 4 else 0

def normalize (r s v : Fin 16) : Fin 16 := axisSwap (edgeType r s) (translate r v)

theorem axisSwap_graph : ∀ i u v, clebsch.Adj (axisSwap i u) (axisSwap i v) ↔ clebsch.Adj u v := by
  decide

theorem translate_graph : ∀ r u v, clebsch.Adj (translate r u) (translate r v) ↔ clebsch.Adj u v := by
  decide

theorem normalize_graph (r s u v : Fin 16) :
    clebsch.Adj (normalize r s u) (normalize r s v) ↔ clebsch.Adj u v := by
  exact (axisSwap_graph _ _ _).trans (translate_graph _ _ _)

theorem normalize_roots : ∀ r s, clebsch.Adj r s → normalize r s r = 0 ∧ normalize r s s = 1 := by
  decide

def normalizeNode (r s : Fin 16) : Option (Fin 16 × Bool) → Option (Fin 16 × Bool)
  | none => none
  | some (v, q) => some (normalize r s v, q)

theorem normalizeNode_graph (r s : Fin 16) (u v : Option (Fin 16 × Bool)) :
    (myc clebsch).Adj (normalizeNode r s u) (normalizeNode r s v) ↔ (myc clebsch).Adj u v := by
  cases u with
  | none => cases v <;> simp [normalizeNode, myc, mycAdj]
  | some u =>
    rcases u with ⟨u, p⟩
    cases v with
    | none => simp [normalizeNode, myc, mycAdj]
    | some v =>
      rcases v with ⟨v, q⟩
      cases p <;> cases q <;> simp [normalizeNode, myc, mycAdj, normalize_graph]

noncomputable section
open scoped Classical

variable {V W : Type} [Fintype V] [Fintype W]

omit [Fintype W] in
theorem pushWeight_nonneg (f : V → W) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v) :
    ∀ u, 0 ≤ pushWeight f w u := by
  intro u
  apply sum_nonneg
  intro v _
  split_ifs <;> first | exact hw v | exact le_rfl

omit [Fintype W] in
theorem pushWeight_at_image (f : V → W) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v) (v : V) :
    w v ≤ pushWeight f w (f v) := by
  have h := single_le_sum (s := univ) (f := fun u ↦ if f u = f v then w u else 0)
    (fun u _ ↦ by dsimp only; split_ifs <;> first | exact hw u | exact le_rfl) (mem_univ v)
  simpa [pushWeight] using h

theorem predicateMass_pushWeight_le (f : V → W) (w : V → ℝ) (hw : ∀ v, 0 ≤ w v)
    (p : W → Prop) (q : V → Prop) [DecidablePred p] [DecidablePred q]
    (hpq : ∀ v, p (f v) → q v) :
    predicateMass p (pushWeight f w) ≤ predicateMass q w := by
  have he : predicateMass p (pushWeight f w) = ∑ v, if p (f v) then w v else 0 := by
    have h := pushWeight_sum f w (fun u ↦ if p u then 1 else 0)
    simpa [predicateMass, mul_ite] using h
  rw [he]
  apply sum_le_sum
  intro v _
  by_cases hp : p (f v)
  · simp [hp, hpq v hp]
  · simp only [if_neg hp]
    split_ifs <;> first | exact hw v | exact le_rfl

end
end Erdos.P23.ClebschTransport
