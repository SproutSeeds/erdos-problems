import Mathlib

/-! Public definitions and the exact statement submitted as an Erdős23 variant. -/
namespace Erdos23
open SimpleGraph BigOperators

/-- The Clebsch graph, represented by four-bit vertices. -/
def clebschGraph : SimpleGraph (Fin 16) :=
  .fromRel fun u v => u.val ^^^ v.val ∈ ([1, 2, 4, 8, 15] : List ℕ)

/-- Adjacency in the Mycielski lift; `none` is the apex and `true` marks twins. -/
def clebschMycielskiAdj : Option (Fin 16 × Bool) → Option (Fin 16 × Bool) → Prop
  | none, none => False
  | none, some (_, b) => b = true
  | some (_, b), none => b = true
  | some (u, b), some (v, c) => clebschGraph.Adj u v ∧ ¬(b = true ∧ c = true)

/-- The Mycielski lift of the Clebsch graph. -/
def clebschMycielski : SimpleGraph (Option (Fin 16 × Bool)) :=
  .fromRel clebschMycielskiAdj

/-- Background weight $r$, an extra $h$ on the cycle $(0,1,3,7,15)$,
independent twin weights $b$, and apex weight $z$. -/
def cycleBackgroundWeight (r h z : ℝ) (b : Fin 16 → ℝ) :
    Option (Fin 16 × Bool) → ℝ
  | none => z
  | some (v, false) => r + if v ∈ ({0, 1, 3, 7, 15} : Finset (Fin 16)) then h else 0
  | some (v, true) => b v

end Erdos23
