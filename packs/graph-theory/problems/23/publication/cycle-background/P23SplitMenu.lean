import P23NonapexSplitKernel

/-! Explicit binding of full split-certificate cuts to the adaptive menu. -/

set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000

namespace Erdos.P23.SplitMenu

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiCut Erdos.P23.MycielskiBoundary
open Erdos.P23.NonapexData Erdos.P23.NonapexSplitKernel

def menuBits : Fin 43 → ℕ := ![38550, 26985, 39270, 26265, 42330, 23205, 49980, 15555, 27030, 38505, 33046, 32489, 16937, 48598, 9289, 56246, 6278, 59257, 6241, 59294, 9362, 56173, 17044, 48491, 33128, 32407, 5761, 59774, 10562, 54973, 18724, 46811, 34328, 31207, 24856, 40679, 37412, 28123, 37954, 27581, 26753, 38782, 0]

def menuCut (k : Fin 43) (v : Fin 16) : Bool := Nat.testBit (menuBits k) v.val

noncomputable def witness : Fin 43 → Fin 16 → Bool :=
  ![parityCut 0,
    fun v ↦ !(parityCut 0 v),
    parityCut 1,
    fun v ↦ !(parityCut 1 v),
    parityCut 2,
    fun v ↦ !(parityCut 2 v),
    parityCut 3,
    fun v ↦ !(parityCut 3 v),
    parityCut 4,
    fun v ↦ !(parityCut 4 v),
    neighborhood clebsch 0,
    fun v ↦ !(neighborhood clebsch 0 v),
    neighborhood clebsch 1,
    fun v ↦ !(neighborhood clebsch 1 v),
    neighborhood clebsch 2,
    fun v ↦ !(neighborhood clebsch 2 v),
    neighborhood clebsch 3,
    fun v ↦ !(neighborhood clebsch 3 v),
    neighborhood clebsch 4,
    fun v ↦ !(neighborhood clebsch 4 v),
    neighborhood clebsch 5,
    fun v ↦ !(neighborhood clebsch 5 v),
    neighborhood clebsch 6,
    fun v ↦ !(neighborhood clebsch 6 v),
    neighborhood clebsch 7,
    fun v ↦ !(neighborhood clebsch 7 v),
    neighborhood clebsch 8,
    fun v ↦ !(neighborhood clebsch 8 v),
    neighborhood clebsch 9,
    fun v ↦ !(neighborhood clebsch 9 v),
    neighborhood clebsch 10,
    fun v ↦ !(neighborhood clebsch 10 v),
    neighborhood clebsch 11,
    fun v ↦ !(neighborhood clebsch 11 v),
    neighborhood clebsch 12,
    fun v ↦ !(neighborhood clebsch 12 v),
    neighborhood clebsch 13,
    fun v ↦ !(neighborhood clebsch 13 v),
    neighborhood clebsch 14,
    fun v ↦ !(neighborhood clebsch 14 v),
    neighborhood clebsch 15,
    fun v ↦ !(neighborhood clebsch 15 v),
    fun _ ↦ false]

theorem witness_menu (k : Fin 43) : AdaptiveMenu (witness k) := by
  fin_cases k
  · exact Or.inr ⟨parityCut 0, Or.inl ⟨0, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 0, Or.inl ⟨0, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨parityCut 1, Or.inl ⟨1, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 1, Or.inl ⟨1, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨parityCut 2, Or.inl ⟨2, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 2, Or.inl ⟨2, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨parityCut 3, Or.inl ⟨3, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 3, Or.inl ⟨3, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨parityCut 4, Or.inl ⟨4, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨parityCut 4, Or.inl ⟨4, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 0, Or.inr ⟨0, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 0, Or.inr ⟨0, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 1, Or.inr ⟨1, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 1, Or.inr ⟨1, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 2, Or.inr ⟨2, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 2, Or.inr ⟨2, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 3, Or.inr ⟨3, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 3, Or.inr ⟨3, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 4, Or.inr ⟨4, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 4, Or.inr ⟨4, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 5, Or.inr ⟨5, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 5, Or.inr ⟨5, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 6, Or.inr ⟨6, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 6, Or.inr ⟨6, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 7, Or.inr ⟨7, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 7, Or.inr ⟨7, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 8, Or.inr ⟨8, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 8, Or.inr ⟨8, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 9, Or.inr ⟨9, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 9, Or.inr ⟨9, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 10, Or.inr ⟨10, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 10, Or.inr ⟨10, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 11, Or.inr ⟨11, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 11, Or.inr ⟨11, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 12, Or.inr ⟨12, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 12, Or.inr ⟨12, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 13, Or.inr ⟨13, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 13, Or.inr ⟨13, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 14, Or.inr ⟨14, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 14, Or.inr ⟨14, rfl⟩, Or.inr rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 15, Or.inr ⟨15, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 15, Or.inr ⟨15, rfl⟩, Or.inr rfl⟩
  · exact Or.inl rfl

def fastNeighborhood (r v : Fin 16) : Bool := decide (clebsch.Adj r v)

private theorem neighborhood_fast : neighborhood clebsch = fastNeighborhood := by
  funext r v
  apply Bool.eq_iff_iff.mpr
  simp only [neighborhood, fastNeighborhood, decide_eq_true_eq]

def fastWitness : Fin 43 → Fin 16 → Bool :=
  ![parityCut 0,
    fun v ↦ !(parityCut 0 v),
    parityCut 1,
    fun v ↦ !(parityCut 1 v),
    parityCut 2,
    fun v ↦ !(parityCut 2 v),
    parityCut 3,
    fun v ↦ !(parityCut 3 v),
    parityCut 4,
    fun v ↦ !(parityCut 4 v),
    fastNeighborhood 0,
    fun v ↦ !(fastNeighborhood 0 v),
    fastNeighborhood 1,
    fun v ↦ !(fastNeighborhood 1 v),
    fastNeighborhood 2,
    fun v ↦ !(fastNeighborhood 2 v),
    fastNeighborhood 3,
    fun v ↦ !(fastNeighborhood 3 v),
    fastNeighborhood 4,
    fun v ↦ !(fastNeighborhood 4 v),
    fastNeighborhood 5,
    fun v ↦ !(fastNeighborhood 5 v),
    fastNeighborhood 6,
    fun v ↦ !(fastNeighborhood 6 v),
    fastNeighborhood 7,
    fun v ↦ !(fastNeighborhood 7 v),
    fastNeighborhood 8,
    fun v ↦ !(fastNeighborhood 8 v),
    fastNeighborhood 9,
    fun v ↦ !(fastNeighborhood 9 v),
    fastNeighborhood 10,
    fun v ↦ !(fastNeighborhood 10 v),
    fastNeighborhood 11,
    fun v ↦ !(fastNeighborhood 11 v),
    fastNeighborhood 12,
    fun v ↦ !(fastNeighborhood 12 v),
    fastNeighborhood 13,
    fun v ↦ !(fastNeighborhood 13 v),
    fastNeighborhood 14,
    fun v ↦ !(fastNeighborhood 14 v),
    fastNeighborhood 15,
    fun v ↦ !(fastNeighborhood 15 v),
    fun _ ↦ false]

private theorem witness_fast : witness = fastWitness := by
  simp only [witness, fastWitness, neighborhood_fast]

private theorem fast_agreement : ∀ k v, menuCut k v = fastWitness k v := by decide

theorem menu_agreement (k : Fin 43) (v : Fin 16) : menuCut k v = witness k v := by
  rw [witness_fast]
  exact fast_agreement k v

theorem menu_member (k : Fin 43) : AdaptiveMenu (menuCut k) := by
  have h : menuCut k = witness k := funext (menu_agreement k)
  rw [h]
  exact witness_menu k

def phaseIndex : Fin 5 → Fin 43 := ![22, 15, 10, 12, 29]

theorem phase_apex : ∀ i, phaseCut i none = false := by decide
theorem phase_originals : ∀ i v, phaseCut i (some (v, false)) = menuCut (phaseIndex i) v := by decide

def Valid (r : Row) : Prop :=
  (∀ k, polarCut r k none = false) ∧
  (∀ k v, polarCut r k (some (v, false)) = menuCut (r.parentIndex k) v)

instance (r : Row) : Decidable (Valid r) := inferInstanceAs (Decidable (_ ∧ _))

theorem phase_coloring (i : Fin 5) :
    coloring (menuCut (phaseIndex i)) (fun v ↦ phaseCut i (some (v, true))) false = phaseCut i := by
  funext v
  cases v with
  | none => exact (phase_apex i).symm
  | some p =>
    rcases p with ⟨v, q⟩
    cases q
    · exact (phase_originals i v).symm
    · rfl

theorem polar_coloring (r : Row) (hv : Valid r) (k : Fin 12) :
    coloring (menuCut (r.parentIndex k)) (fun v ↦ polarCut r k (some (v, true))) false = polarCut r k := by
  funext v
  cases v with
  | none => exact (hv.1 k).symm
  | some p =>
    rcases p with ⟨v, q⟩
    cases q
    · exact (hv.2 k v).symm
    · rfl

end Erdos.P23.SplitMenu
