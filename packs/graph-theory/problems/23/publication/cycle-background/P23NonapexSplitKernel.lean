import P23NonapexData
import P23SplitFamilyCertificate

/-! The finite coefficient interface for nonapex split-family certificates. -/

set_option autoImplicit false

namespace Erdos.P23.NonapexSplitKernel

open Finset SimpleGraph
open Erdos.P23.NonapexData Erdos.P23.SignedCutCertificate
open Erdos.P23.WeightedCutMixture Erdos.P23.LocalPhaseArithmetic

structure Row where
  supportBits : ℕ
  goodBits : ℕ
  denominator : ℕ
  multiplicity : Fin 12 → ℕ
  cutBits : Fin 12 → ℕ
  parentIndex : Fin 12 → Fin 43
  maxima : Fin 33 → Fin 5 → ℤ
  phaseMaxBits : Fin 5 → Fin 33 → ℕ

def support (r : Row) (v : Node) : Bool := Nat.testBit r.supportBits (nodeIndex v).val
def goodSet (r : Row) (v : Node) : Bool := Nat.testBit r.goodBits (nodeIndex v).val
def polarCut (r : Row) (k : Fin 12) (v : Node) : Bool := Nat.testBit (r.cutBits k) (nodeIndex v).val
def classMaximum (r : Row) (v : Node) (i : Fin 5) : ℤ := r.maxima (nodeIndex v) i
def targetCount (r : Row) : ℤ := 2 * (r.denominator : ℤ) / 5
def polarCount (r : Row) (v u : Node) : ℤ := count graph (polarCut r) r.multiplicity v u
def coefficientDefect (r : Row) (v : Node) : ℤ :=
  ∑ u, if support r u then classMaximum r v (group u) - polarCount r v u else 0

def phaseBits : Fin 5 → ℕ := ![4294918804, 4294958006, 3187638550, 4293607977, 4294956733]
def phaseCut (i : Fin 5) (v : Node) : Bool := Nat.testBit (phaseBits i) (nodeIndex v).val
def phaseMaximum (r : Row) (i : Fin 5) (v : Node) (j : Fin 5) : ℤ :=
  if Nat.testBit (r.phaseMaxBits i (nodeIndex v)) j.val then 1 else 0

def rayCoeff (c : Node → Bool) (j l : Fin 10) : ℤ :=
  coefficient graph c (extra j) (extra l) -
  coefficient graph c (extra j) (coreRep (extraClass l)) -
  coefficient graph c (coreRep (extraClass j)) (extra l) +
  coefficient graph c (coreRep (extraClass j)) (coreRep (extraClass l))

def polarRayCoeff (r : Row) (j l : Fin 10) : ℤ :=
  ∑ k, (r.multiplicity k : ℤ) * rayCoeff (polarCut r k) j l

def restrictedRay (r : Row) (j : Fin 10) (v : Node) : ℤ :=
  if goodSet r (extra j) then ray j v else 0

def ShapeValid (r : Row) : Prop :=
  0 < r.denominator ∧ (∑ k, r.multiplicity k) = r.denominator ∧
  5 * targetCount r = 2 * (r.denominator : ℤ) ∧
  (∀ v, core v = true → support r v = true) ∧
  (∀ v, support r v = true → goodSet r v = true) ∧
  (∀ v, goodSet r v = true → good v = true)

def PolarProfileValid (r : Row) : Prop :=
  (∀ v u, support r u = true → polarCount r v u ≤ classMaximum r v (group u)) ∧
  (∀ v, (∑ i, classMaximum r v i) ≤ targetCount r) ∧
  (∀ v, goodSet r v = true →
    (∑ i, classMaximum r v i) = targetCount r ∧
      ∀ u, support r u = true → polarCount r v u = classMaximum r v (group u)) ∧
  (∀ v, goodSet r v = false → (r.denominator : ℤ) ≤
    15 * (targetCount r - (∑ i, classMaximum r v i) + coefficientDefect r v))

def PhaseProfileValid (r : Row) : Prop :=
  (∀ i v u, support r u = true → coefficient graph (phaseCut i) v u ≤ phaseMaximum r i v (group u)) ∧
  (∀ i v, (∑ j, phaseMaximum r i v j) ≤ 2) ∧
  (∀ i v, goodSet r v = true →
    (∑ j, phaseMaximum r i v j) = (if group v = i ∨ group v = next i then 1 else 0) ∧
      ∀ u, support r u = true → coefficient graph (phaseCut i) v u = phaseMaximum r i v (group u))

def FlatValid (r : Row) : Prop :=
  (∀ i j l, goodSet r (extra j) = true → goodSet r (extra l) = true →
    rayCoeff (phaseCut i) j l ≤ 0 ∧
      (support r (extra j) = true ∨ support r (extra l) = true → rayCoeff (phaseCut i) j l = 0)) ∧
  (∀ j l, goodSet r (extra j) = true → goodSet r (extra l) = true →
    polarRayCoeff r j l ≤ 0 ∧
      (support r (extra j) = true ∨ support r (extra l) = true → polarRayCoeff r j l = 0))

def ProjectionValid (r : Row) : Prop :=
  ∀ u v, Erdos.P23.SupportProjection.projectionCoeff (goodSet r) group coreRep u v =
    ∑ j, if extra j = u then restrictedRay r j v else 0

instance (r : Row) : Decidable (ShapeValid r) := inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _))
instance (r : Row) : Decidable (PolarProfileValid r) := inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))
instance (r : Row) : Decidable (PhaseProfileValid r) := inferInstanceAs (Decidable (_ ∧ _ ∧ _))
instance (r : Row) : Decidable (FlatValid r) := inferInstanceAs (Decidable (_ ∧ _))
instance (r : Row) : Decidable (ProjectionValid r) := inferInstanceAs (Decidable (∀ u v, _))

end Erdos.P23.NonapexSplitKernel
