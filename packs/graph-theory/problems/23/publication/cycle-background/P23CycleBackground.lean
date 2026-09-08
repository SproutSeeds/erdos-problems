import P23CycleBackgroundData

/-! Complete background/cycle family; arbitrary twins, apex, and all boundary cases. -/
set_option autoImplicit false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000
namespace Erdos.P23.CycleBackground
open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiCut Erdos.P23.MycielskiTemplate
open Erdos.P23.MycielskiBoundary Erdos.P23.MycielskiNormalForm
open Erdos.P23.CutL1 Erdos.P23.SignedCutCertificate Erdos.P23.WeightedCutMixture
open Erdos.P23.FreeMassConeKernel Erdos.P23.CycleBackgroundData
open Erdos.P23.MycielskiFreeTwinExample (cuts parityIndex)
open Erdos.P23.SplitMenu
noncomputable section
open scoped Classical

def original (r h : ℝ) (v : Fin 16) : ℝ := r+h*(cycleIndicator v : ℝ)
def rayReal (c : Fin 5) (i : Fin 3) (v : Fin 16) : ℝ := (ray c i v : ℝ)
def apexReal (c : Fin 5) (i : Fin 3) : ℝ := (apex c i : ℝ)
def price (c : Fin 5) (i : Fin 3) : ℝ := (priceNumerator c i : ℝ)/10
def probability (c : Fin 5) (j : Fin 10) : ℝ := (numerator c j : ℝ)/10

theorem probability_nonneg (c : Fin 5) (j : Fin 10) : 0 ≤ probability c j := by
  apply div_nonneg _ (by norm_num)
  exact_mod_cast numerator_nonneg c j

theorem probability_sum (c : Fin 5) : (∑ j, probability c j)=1 := by
  have hn : (∑ j, (numerator c j : ℝ))=10 := by exact_mod_cast numerator_sum c
  simp only [probability, ← sum_div, hn]
  norm_num

theorem ray_mass_real (c : Fin 5) (i : Fin 3) :
    mass (rayReal c i)=(16*vertices c i 0+5*vertices c i 1 : ℤ) := by
  change (∑ v, (ray c i v : ℝ))= _
  exact_mod_cast ray_mass c i

theorem selected_real (c : Fin 5) (i : Fin 3) (j : Fin 10) (v : Fin 16) :
    selectedProfile clebsch (rayReal c i) (apexReal c i) (cuts j) v (choices c j v)=
      (selectedInt c i j v : ℝ) := by
  have hp (q : Bool) : profile clebsch (rayReal c i) (cuts j) v q=(profileInt c i j v q : ℝ) := by
    simp [profile, rayReal, profileInt, Int.cast_sum, Int.cast_ite]
  simp only [selectedProfile, hp, selectedInt, apexReal, Int.cast_add, Int.cast_ite, Int.cast_zero]
  cases choices c j v <;> simp

theorem cell_columns (c : Fin 5) (i : Fin 3) (v : Fin 16) :
    (∑ j, probability c j*selectedProfile clebsch (rayReal c i) (apexReal c i)
      (cuts j) v (choices c j v)) ≤ price c i := by
  have hn : (∑ j, (numerator c j : ℝ)*(selectedInt c i j v : ℝ)) ≤ (priceNumerator c i : ℝ) := by
    exact_mod_cast columns_valid c i v
  simp only [probability, price, selected_real, div_mul_eq_mul_div, ← sum_div]
  linarith

theorem cell_parents (c : Fin 5) (i k : Fin 3) :
    meanPair clebsch cuts (probability c) (rayReal c i) (rayReal c k)=
      2*(parentTable c i k : ℝ) := by
  have hn : (∑ j, (numerator c j : ℝ)*(pairInt clebsch (cuts j) (ray c i) (ray c k) : ℝ))=20*(parentTable c i k : ℝ) := by
    exact_mod_cast parents_valid c i k
  have hp (j : Fin 10) : pair clebsch (cuts j) (rayReal c i) (rayReal c k)=
      (pairInt clebsch (cuts j) (ray c i) (ray c k) : ℝ) := by
    exact pair_cast clebsch (cuts j) (ray c i) (ray c k)
  simp only [meanPair, probability, hp, div_mul_eq_mul_div, ← sum_div]
  linarith

theorem cell_coefficients (c : Fin 5) (i k : Fin 3) :
    ((mass (rayReal c i)+apexReal c i)*price c k+
     (mass (rayReal c k)+apexReal c k)*price c i)/2-(parentTable c i k : ℝ)-
       25*price c i*price c k/4=(remainder c i k : ℝ) := by
  have hn := congrArg (fun x : ℚ ↦ (x : ℝ)) (coefficients_valid c i k)
  norm_num only [Rat.cast_add, Rat.cast_sub, Rat.cast_mul, Rat.cast_div, Rat.cast_intCast, Rat.cast_ofNat] at hn
  simpa only [ray_mass_real, apexReal, price, Int.cast_add, mul_div_assoc] using hn

theorem cone_menu (c : Fin 5) (a : Fin 3 → ℝ) (ha : ∀ i, 0 ≤ a i)
    (b : Fin 16 → ℝ) (hb : ∀ v, 0 ≤ b v) :
    MenuBound (combination a (rayReal c)) b (∑ i, a i*apexReal c i) := by
  obtain ⟨j,hj⟩ := completed_cell clebsch (rayReal c) (apexReal c) (price c) cuts
    (choices c) (probability c) (fun i k ↦ (parentTable c i k : ℝ))
    (fun (_ : Fin 3) (_ : Fin 0) ↦ (0 : ℝ)) (fun (_ : Fin 0) ↦ (0 : ℝ))
    (fun i k ↦ (remainder c i k : ℝ)) (probability_nonneg c) (probability_sum c)
    (cell_columns c) (cell_parents c) (by intro i k; simpa using cell_coefficients c i k)
    (by intro k; exact Fin.elim0 k)
    (by intro i k; change (0 : ℝ) ≤ (remainder c i k : ℝ); exact_mod_cast remainder_nonneg c i k) a ha b hb
  exact ⟨cuts j,menu_member (parityIndex j),hj⟩

theorem cone_coordinates (c : Fin 5) (a : Fin 3 → ℝ) (v : Fin 16) :
    combination a (rayReal c) v = original (∑ i, a i*(vertices c i 0 : ℝ))
      (∑ i, a i*(vertices c i 1 : ℝ)) v := by
  simp only [combination, rayReal, ray, original, Int.cast_add, Int.cast_mul,
    mul_add, sum_add_distrib, ← mul_assoc, ← sum_mul]

theorem coordinates_suffice (r h z : ℝ) (c : Fin 5) (a : Fin 3 → ℝ)
    (ha : ∀ i, 0 ≤ a i)
    (hr : (∑ i, a i*(vertices c i 0 : ℝ))=r)
    (hh : (∑ i, a i*(vertices c i 1 : ℝ))=h)
    (hz : (∑ i, a i*(vertices c i 2 : ℝ))=z)
    (b : Fin 16 → ℝ) (hb : ∀ v, 0 ≤ b v) : MenuBound (original r h) b z := by
  have ho : combination a (rayReal c)=original r h := by funext v; rw [cone_coordinates,hr,hh]
  have hp := cone_menu c a ha b hb
  simpa only [ho, apexReal, apex, hz] using hp

/-- Five explicit nonnegative-ray decompositions cover the entire orthant. -/
theorem all_parameters_menu (r h z : ℝ) (hr : 0 ≤ r) (hh : 0 ≤ h) (hz : 0 ≤ z)
    (b : Fin 16 → ℝ) (hb : ∀ v, 0 ≤ b v) : MenuBound (original r h) b z := by
  by_cases low : z ≤ 3*r
  · apply coordinates_suffice r h z 0 ![r-z/3,h,z/3] _ _ _ _ b hb
    · intro i; fin_cases i <;> simp <;> linarith
    all_goals norm_num [vertices, Fin.sum_univ_succ, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.cons_val_four, Matrix.vecHead, Matrix.vecTail]
  · by_cases mid : z ≤ 3*r+2*h
    · by_cases ten : z ≤ 6*r
      · apply coordinates_suffice r h z 1 ![h-(z-3*r)/2,(6*r-z)/3,(z-3*r)/6] _ _ _ _ b hb
        · intro i; fin_cases i <;> simp <;> linarith
        all_goals
          norm_num [vertices, Fin.sum_univ_succ, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.cons_val_four, Matrix.vecHead, Matrix.vecTail]
          ring
      · apply coordinates_suffice r h z 3 ![h-(z-3*r)/2,r/2,(z-6*r)/2] _ _ _ _ b hb
        · intro i; fin_cases i <;> simp <;> linarith
        all_goals norm_num [vertices, Fin.sum_univ_succ, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.cons_val_four, Matrix.vecHead, Matrix.vecTail] <;> ring
    · by_cases ten : 2*h ≤ 3*r
      · apply coordinates_suffice r h z 2 ![z-3*r-2*h,r-2*h/3,h/3] _ _ _ _ b hb
        · intro i; fin_cases i <;> simp <;> linarith
        all_goals norm_num [vertices, Fin.sum_univ_succ, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.cons_val_four, Matrix.vecHead, Matrix.vecTail] <;> ring
      · apply coordinates_suffice r h z 4 ![z-3*r-2*h,r/2,h-3*r/2] _ _ _ _ b hb
        · intro i; fin_cases i <;> simp <;> linarith
        all_goals norm_num [vertices, Fin.sum_univ_succ, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.cons_val_four, Matrix.vecHead, Matrix.vecTail] <;> ring

theorem all_parameters_graph (r h z : ℝ) (hr : 0 ≤ r) (hh : 0 ≤ h) (hz : 0 ≤ z)
    (b : Fin 16 → ℝ) (hb : ∀ v, 0 ≤ b v) :
    ∃ d, 25*cost (myc clebsch) (weights (original r h) b z) d ≤ (mass (original r h)+mass b+z)^2 := by
  obtain ⟨c,_,hc⟩ := all_parameters_menu r h z hr hh hz b hb
  exact ⟨coloring c (optimalTwins clebsch (original r h) z c) false,by rw [cost_optimalTwins]; exact hc⟩

theorem symmetry_menu (r h z : ℝ) (hr : 0 ≤ r) (hh : 0 ≤ h) (hz : 0 ≤ z)
    (b : Fin 16 → ℝ) (hb : ∀ v, 0 ≤ b v)
    (u : Fin 16) (i : Fin 5) (k : Fin 24) :
    MenuBound (original r h ∘ symmetry u i k) b z := by
  have hp := all_parameters_menu r h z hr hh hz (b ∘ (symmetry u i k).symm) (fun v ↦ hb _)
  have ht := (menuBound_symmetry_iff u i k (original r h) (b ∘ (symmetry u i k).symm) z).mpr hp
  simpa only [Function.comp_assoc, Equiv.symm_comp_self, Function.comp_id] using ht

end
end Erdos.P23.CycleBackground
