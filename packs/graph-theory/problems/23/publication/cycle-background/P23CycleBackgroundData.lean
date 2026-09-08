import P23FreeMassConeKernel
import P23MycielskiFreeTwinExample
import P23SignedCutCertificate

/-! Five ordinary edge/cap cone certificates for a cycle above a uniform background. -/
set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 200000000
namespace Erdos.P23.CycleBackgroundData
open Finset
open Erdos.P23.WeightedClebsch Erdos.P23.SignedCutCertificate
open Erdos.P23.MycielskiFreeTwinExample (cuts)

def cycleIndicator (v : Fin 16) : ℤ := if v=0 ∨ v=1 ∨ v=3 ∨ v=7 ∨ v=15 then 1 else 0

def vertices : Fin 5 → Fin 3 → Fin 3 → ℤ := ![![![(1),(0),(0)],![(0),(1),(0)],![(1),(0),(3)]],![![(0),(1),(0)],![(1),(0),(3)],![(2),(3),(12)]],![![(0),(0),(1)],![(1),(0),(3)],![(2),(3),(12)]],![![(0),(1),(0)],![(2),(3),(12)],![(0),(1),(2)]],![![(0),(0),(1)],![(2),(3),(12)],![(0),(1),(2)]]]

def numerator : Fin 5 → Fin 10 → ℤ := ![![(1),(1),(1),(1),(1),(1),(1),(1),(1),(1)],![(1),(1),(1),(1),(1),(1),(1),(1),(1),(1)],![(1),(1),(1),(1),(1),(1),(1),(1),(1),(1)],![(0),(2),(2),(0),(0),(2),(2),(0),(2),(0)],![(0),(2),(2),(0),(0),(2),(2),(0),(2),(0)]]

def priceNumerator : Fin 5 → Fin 3 → ℤ := ![![(10),(4),(25)],![(4),(25),(80)],![(0),(25),(80)],![(4),(80),(8)],![(0),(80),(8)]]

def choices : Fin 5 → Fin 10 → Fin 16 → Bool := ![![![false,true,true,false,true,false,false,true,false,true,true,false,true,false,false,true],![true,false,false,true,false,true,true,false,true,false,false,true,false,true,true,false],![false,true,true,false,false,true,true,false,true,false,false,true,true,false,false,true],![true,false,false,true,true,false,false,true,false,true,true,false,false,true,true,false],![false,true,false,true,true,false,true,false,true,false,true,false,false,true,false,true],![true,false,true,false,false,true,false,true,false,true,false,true,true,false,true,false],![false,false,true,true,true,true,false,false,true,true,false,false,false,false,true,true],![true,true,false,false,false,false,true,true,false,false,true,true,true,true,false,false],![false,true,true,false,true,false,false,true,true,false,false,true,false,true,true,false],![true,false,false,true,false,true,true,false,false,true,true,false,true,false,false,true]],![![false,true,true,false,true,false,false,true,true,true,true,true,true,false,false,true],![true,false,false,true,false,true,true,true,true,false,false,true,false,true,true,true],![false,true,true,true,false,true,true,true,true,false,false,true,true,false,false,true],![true,false,false,true,true,true,false,true,false,true,true,true,false,true,true,false],![false,true,true,true,true,true,true,false,true,false,true,false,false,true,false,true],![true,true,true,true,false,true,false,true,false,true,false,true,true,false,true,false],![true,true,true,true,true,true,true,false,true,true,false,false,false,true,true,true],![true,true,true,false,true,false,true,true,false,true,true,true,true,true,true,false],![true,true,true,false,true,false,false,true,true,true,false,true,true,true,true,true],![true,false,false,true,true,true,true,false,true,true,true,false,true,true,true,true]],![![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true]],![![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![true,false,false,true,false,true,true,true,true,true,true,true,false,true,true,true],![false,true,true,true,true,true,true,true,true,false,true,true,true,false,false,true],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![true,true,true,true,false,true,false,true,false,true,true,true,true,true,true,false],![true,true,true,true,true,true,true,false,true,true,true,false,false,false,true,true],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![true,true,true,false,true,false,false,true,true,false,true,true,true,true,true,true],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false]],![![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false],![true,true,true,true,true,true,true,true,true,true,true,true,true,true,true,true],![false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false]]]

def parentTable : Fin 5 → Fin 3 → Fin 3 → ℚ := ![![![(8),(5/2),(8)],![(5/2),(1),(5/2)],![(8),(5/2),(8)]],![![(1),(5/2),(8)],![(5/2),(8),(47/2)],![(8),(47/2),(71)]],![![(0),(0),(0)],![(0),(8),(47/2)],![(0),(47/2),(71)]],![![(1),(8),(1)],![(8),(71),(8)],![(1),(8),(1)]],![![(0),(0),(0)],![(0),(71),(8)],![(0),(8),(1)]]]

def remainder : Fin 5 → Fin 3 → Fin 3 → ℚ := ![![![(7/4),(7/10),(47/8)],![(7/10),(0),(13/10)],![(47/8),(13/10),(7/16)]],![![(0),(13/10),(19/5)],![(13/10),(7/16),(5/4)],![(19/5),(5/4),(1)]],![![(0),(5/4),(4)],![(5/4),(7/16),(5/4)],![(4),(5/4),(1)]],![![(0),(19/5),(2/5)],![(19/5),(1),(18/5)],![(2/5),(18/5),(3/5)]],![![(0),(4),(2/5)],![(4),(1),(18/5)],![(2/5),(18/5),(3/5)]]]

def ray (c : Fin 5) (i : Fin 3) (v : Fin 16) : ℤ := vertices c i 0+vertices c i 1*cycleIndicator v
def apex (c : Fin 5) (i : Fin 3) : ℤ := vertices c i 2
def profileInt (c : Fin 5) (i : Fin 3) (j : Fin 10) (v : Fin 16) (q : Bool) : ℤ :=
  ∑ u, if clebsch.Adj v u ∧ cuts j u=q then ray c i u else 0
def selectedInt (c : Fin 5) (i : Fin 3) (j : Fin 10) (v : Fin 16) : ℤ :=
  (if choices c j v then 0 else apex c i)+profileInt c i j v (choices c j v)

theorem numerator_nonneg : ∀ c j, 0 ≤ numerator c j := by decide +kernel
theorem numerator_sum : ∀ c, (∑ j, numerator c j)=10 := by decide +kernel
theorem ray_mass : ∀ c i, (∑ v, ray c i v)=16*vertices c i 0+5*vertices c i 1 := by decide +kernel
theorem columns_valid : ∀ c i v,
    (∑ j, numerator c j*selectedInt c i j v) ≤ priceNumerator c i := by decide +kernel
theorem parents_valid : ∀ c i k,
    (∑ j, (numerator c j : ℚ)*(pairInt clebsch (cuts j) (ray c i) (ray c k) : ℚ))=20*parentTable c i k := by decide +kernel
theorem remainder_nonneg : ∀ c i k, 0 ≤ remainder c i k := by decide +kernel
theorem coefficients_valid : ∀ c i k,
    (((16*vertices c i 0+5*vertices c i 1+apex c i : ℤ) : ℚ)*(priceNumerator c k : ℚ)/10+
     ((16*vertices c k 0+5*vertices c k 1+apex c k : ℤ) : ℚ)*(priceNumerator c i : ℚ)/10)/2-
       parentTable c i k-25*((priceNumerator c i : ℚ)/10)*((priceNumerator c k : ℚ)/10)/4=remainder c i k := by decide +kernel

end Erdos.P23.CycleBackgroundData
