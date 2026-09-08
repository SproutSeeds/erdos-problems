import P23SignedCutCertificate
import P23LocalPhaseArithmetic
import P23MycielskiPentagon

/-!
Exact data for the nonapex two-twin pentagon (0,1,25,6,18).
Each of five phases averages two full cuts with weight 1/2.
The finite assertions use ordinary kernel reduction.
-/

set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000

namespace Erdos.P23.NonapexData

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
open Erdos.P23.SignedCutCertificate

abbrev Node := Option (Fin 16 × Bool)
abbrev graph : SimpleGraph Node := myc clebsch

def nodeIndex : Node → Fin 33
  | none => 32
  | some (v, false) => ⟨v.val, by omega⟩
  | some (v, true) => ⟨v.val + 16, by omega⟩

def coreRep : Fin 5 → Node :=
  ![some (0, false), some (1, false), some (9, true), some (6, false), some (2, true)]

def core (v : Node) : Bool := decide (nodeIndex v ∈ ([0, 1, 25, 6, 18] : List (Fin 33)))

def good (v : Node) : Bool :=
  decide (nodeIndex v ∈ ([0, 1, 2, 3, 4, 6, 8, 9, 13, 14, 18, 20, 25, 30, 32] : List (Fin 33)))

def group (v : Node) : Fin 5 :=
  ![0, 1, 4, 0, 4, 0, 3, 0, 1, 2, 0, 0, 0, 3, 2, 0,
    0, 0, 4, 0, 4, 0, 0, 0, 0, 2, 0, 0, 0, 0, 2, 0, 3] (nodeIndex v)

def extra : Fin 10 → Node :=
  ![some (3, false), some (8, false), some (9, false), some (14, false), some (14, true),
    some (13, false), none, some (2, false), some (4, false), some (4, true)]

def extraClass : Fin 10 → Fin 5 := ![0, 1, 2, 2, 2, 3, 3, 4, 4, 4]

def baseInt (v : Node) : ℤ := if core v then 1 else 0
def base (v : Node) : ℝ := (baseInt v : ℝ)

def ray (j : Fin 10) (v : Node) : ℤ :=
  (if v = extra j then 1 else 0) - (if v = coreRep (extraClass j) then 1 else 0)

def cutMask (i : Fin 5) (k : Fin 2) : ℕ :=
  ![![3284124476, 3284091540], ![3281426070, 3281443766],
    ![1110021737, 2174124310], ![1119446681, 2165751254],
    ![1119705765, 1118688957]] i k

def fixedCut (i : Fin 5) (k : Fin 2) (v : Node) : Bool :=
  Nat.testBit (cutMask i k) (nodeIndex v).val

noncomputable def parentCut (i : Fin 5) (k : Fin 2) : Fin 16 → Bool :=
  ![![parityCut 3, neighborhood clebsch 6],
    ![parityCut 0, fun v ↦ !(neighborhood clebsch 2 v)],
    ![fun v ↦ !(parityCut 4 v), neighborhood clebsch 0],
    ![fun v ↦ !(parityCut 1 v), fun v ↦ !(neighborhood clebsch 1 v)],
    ![fun v ↦ !(parityCut 2 v), fun v ↦ !(neighborhood clebsch 9 v)]] i k

def profileCount (i : Fin 5) (k : Fin 2) (v : Node) : ℕ :=
  ∑ u, if graph.Adj v u ∧ fixedCut i k u = fixedCut i k v ∧ core u = true then 1 else 0

def rayCoeff (i : Fin 5) (k : Fin 2) (j l : Fin 10) : ℤ :=
  coefficient graph (fixedCut i k) (extra j) (extra l) -
  coefficient graph (fixedCut i k) (extra j) (coreRep (extraClass l)) -
  coefficient graph (fixedCut i k) (coreRep (extraClass j)) (extra l) +
  coefficient graph (fixedCut i k) (coreRep (extraClass j)) (coreRep (extraClass l))

theorem core_good : ∀ v, core v = true → good v = true := by decide
theorem core_iff : ∀ v, core v = true ↔ v = coreRep 0 ∨ v = coreRep 1 ∨
    v = coreRep 2 ∨ v = coreRep 3 ∨ v = coreRep 4 := by decide
theorem extra_good : ∀ j, good (extra j) = true ∧ core (extra j) = false := by decide
theorem core_mass : (∑ v, baseInt v) = 5 := by decide
theorem original_colors : ∀ i k v, fixedCut i k (some (v, false)) = parentCut i k v := by
  intro i k v
  fin_cases i <;> fin_cases k <;> fin_cases v <;>
    norm_num [parentCut, neighborhood, clebsch, fixedCut, cutMask, nodeIndex,
      parityCut, Erdos.P23.WeightedClebsch.cutMask] <;> decide
theorem apex_color : ∀ i k, fixedCut i k none = false := by decide
theorem base_pair : ∀ i k, pairInt graph (fixedCut i k) baseInt baseInt = 2 := by decide

theorem good_profiles : ∀ i v, good v = true →
    profileCount i 0 v + profileCount i 1 v =
      if group v = i ∨ group v = Erdos.P23.LocalPhaseArithmetic.next i then 2 else 0 := by decide

theorem bad_profiles : ∀ i v, good v = false →
    profileCount i 0 v + profileCount i 1 v ≤ 2 := by decide

theorem bad_profile_sum : ∀ v, good v = false →
    (∑ i, (profileCount i 0 v + profileCount i 1 v)) ≤ 3 := by decide

theorem flat_coefficients : ∀ i j l, rayCoeff i 0 j l + rayCoeff i 1 j l ≤ 0 := by decide

theorem ray_pair (i : Fin 5) (k : Fin 2) (j l : Fin 10) :
    pairInt graph (fixedCut i k) (ray j) (ray l) = rayCoeff i k j l := by
  simp only [pairInt, ray, rayCoeff, sub_mul, mul_sub, sum_sub_distrib,
    ite_mul, one_mul, zero_mul, sum_ite_eq', mem_univ, ↓reduceIte]
  ring

def projectionCoeff (u v : Node) : ℤ :=
  (if good u = true ∧ u = v then 1 else 0) -
    (if good u = true ∧ coreRep (group u) = v then 1 else 0)

theorem projection_coefficients : ∀ u v,
    projectionCoeff u v = ∑ j, if extra j = u then ray j v else 0 := by decide

theorem flat_pair_bound : ∀ i j l,
    pairInt graph (fixedCut i 0) (ray j) (ray l) +
      pairInt graph (fixedCut i 1) (ray j) (ray l) ≤ 0 := by
  intro i j l
  simpa only [ray_pair] using flat_coefficients i j l

theorem parentCut_menu (i : Fin 5) (k : Fin 2) : AdaptiveMenu (parentCut i k) := by
  fin_cases i <;> fin_cases k
  · exact Or.inr ⟨parityCut 3, Or.inl ⟨3, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 6, Or.inr ⟨6, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 0, Or.inl ⟨0, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 2, Or.inr ⟨2, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨parityCut 4, Or.inl ⟨4, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 0, Or.inr ⟨0, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 1, Or.inl ⟨1, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 1, Or.inr ⟨1, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨parityCut 2, Or.inl ⟨2, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 9, Or.inr ⟨9, rfl⟩, Or.inr rfl⟩

end Erdos.P23.NonapexData
