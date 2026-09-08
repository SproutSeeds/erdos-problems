import P23CutPerturbation

/-!
# Exact tangent cone and a neighborhood of one apex pentagon

The core is original 0, original 1, twin 0, apex, twin 1 in cyclic order.
Five full cuts use only the constant and two neighborhood original cuts.
All finite graph facts below are checked by ordinary kernel reduction.
This is a partial Step 4 theorem, not the all-weight M(Clebsch) theorem.
-/

set_option autoImplicit false
set_option maxRecDepth 30000
set_option maxHeartbeats 1000000

namespace Erdos.P23.MycielskiPentagon

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood Erdos.P23.WeightedClebsch
open Erdos.P23.MycielskiTemplate Erdos.P23.MycielskiCut
open Erdos.P23.MycielskiBoundary Erdos.P23.MycielskiSupport
open Erdos.P23.MycielskiSeparated Erdos.P23.CutPerturbation
noncomputable section
open scoped Classical

abbrev Node := Option (Fin 16 × Bool)
abbrev graph : SimpleGraph Node := myc clebsch

instance : DecidableRel graph.Adj := by
  intro u v
  cases u <;> cases v <;> simp only [graph, myc, mycAdj] <;> infer_instance

instance : DecidableRel cycleFive.Adj := fun _ _ ↦
  inferInstanceAs (Decidable ((_ : ℕ) = _ ∨ (_ : ℕ) = _))

def core : Node → Bool
  | none => true
  | some (v, _) => decide (v = 0 ∨ v = 1)

def good : Node → Bool
  | none => true
  | some (v, _) => decide (clebsch.Adj 0 v ∨ clebsch.Adj 1 v)

def group : Node → Fin 5
  | none => 3
  | some (v, false) => if clebsch.Adj 1 v then 0 else if clebsch.Adj 0 v then 1 else 3
  | some (v, true) => if clebsch.Adj 0 v then 4 else 2

def fixedCut (i : Fin 5) : Node → Bool
  | none => cycleCut i 3
  | some (v, false) => cycleCut i (group (some (v, false)))
  | some (v, true) => if good (some (v, true)) then
      cycleCut i (group (some (v, true))) else true

def parentCut (i : Fin 5) : Fin 16 → Bool :=
  ![fun _ ↦ false, neighborhood clebsch 0, neighborhood clebsch 0,
    neighborhood clebsch 1, neighborhood clebsch 1] i

def base (v : Node) : ℝ := if core v then 1 else 0
def groupMass (w : Node → ℝ) : Fin 5 → ℝ := pushWeight group (part good w)
def removedMass (w : Node → ℝ) : ℝ := mass (part (fun v ↦ !(good v)) w)
def outsideMass (w : Node → ℝ) : ℝ := mass (part (fun v ↦ !(core v)) w)
def variation (d : Node → ℝ) (i : Fin 5) : ℝ := linearCost graph base d (fixedCut i)

theorem core_good : ∀ v, core v = true → good v = true := by decide

theorem good_hom : ∀ u v, graph.Adj u v → good u = true → good v = true →
    cycleFive.Adj (group u) (group v) := by decide

theorem cut_good : ∀ i v, good v = true → fixedCut i v = cycleCut i (group v) := by decide

theorem shield : ∀ i u v, graph.Adj u v → good u = false → core v = true →
    fixedCut i u ≠ fixedCut i v := by decide

theorem original_colors : ∀ i v, fixedCut i (some (v, false)) = parentCut i v := by
  intro i v
  have h : ¬(clebsch.Adj 0 v ∧ clebsch.Adj 1 v) := by
    rintro ⟨h0, h1⟩
    exact clebsch_no_triangle v 0 1 (by decide) h0.symm h1.symm
  fin_cases i <;> by_cases h0 : clebsch.Adj 0 v <;> by_cases h1 : clebsch.Adj 1 v <;>
    simp_all [fixedCut, group, parentCut, neighborhood, cycleCut]

theorem apex_color : ∀ i, fixedCut i none = false := by decide

theorem fixedCut_coloring (i : Fin 5) :
    coloring (parentCut i) (fun v ↦ fixedCut i (some (v, true))) false = fixedCut i := by
  funext v
  cases v with
  | none => exact (apex_color i).symm
  | some p =>
    rcases p with ⟨v, q⟩
    cases q
    · exact (original_colors i v).symm
    · rfl

theorem parentCut_menu (i : Fin 5) : AdaptiveMenu (parentCut i) := by
  fin_cases i
  · exact Or.inl rfl
  · exact Or.inr ⟨neighborhood clebsch 0, Or.inr ⟨0, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 0, Or.inr ⟨0, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 1, Or.inr ⟨1, rfl⟩, Or.inl rfl⟩
  · exact Or.inr ⟨neighborhood clebsch 1, Or.inr ⟨1, rfl⟩, Or.inl rfl⟩

theorem group_mass_partition (w : Node → ℝ) :
    mass (groupMass w) + removedMass w = mass w := by
  rw [groupMass, pushWeight_mass]
  exact part_mass_partition good w

theorem removed_nonneg (w : Node → ℝ) (hw : ∀ v, core v = false → 0 ≤ w v) :
    0 ≤ removedMass w := by
  unfold removedMass mass
  apply sum_nonneg
  intro v _
  cases hg : good v
  · have hc : core v = false := by
      cases hc : core v
      · rfl
      · have h := core_good v hc
        simp [hg] at h
    simpa [part, hg] using hw v hc
  · simp [part, hg]

theorem removed_le_outside (w : Node → ℝ) (hw : ∀ v, 0 ≤ w v) :
    removedMass w ≤ outsideMass w := by
  unfold removedMass outsideMass mass
  apply sum_le_sum
  intro v _
  cases hc : core v
  · cases hg : good v <;> simp [part, hc, hg, hw]
  · have hg := core_good v hc
    simp [part, hc, hg]

theorem fixedCut_product_bound (w : Node → ℝ) (hw : ∀ v, 0 ≤ w v) (i : Fin 5) :
    cost graph w (fixedCut i) ≤
      groupMass w i * groupMass w (Fin.ofNat 5 (i.val + 1)) + removedMass w * outsideMass w := by
  have hs (v : Node) (hv : part good w v ≠ 0) : good v = true := by
    cases hg : good v
    · simp [part, hg] at hv
    · rfl
  have he := cost_eq_of_support_agreement graph (part good w) (fixedCut i)
    (cycleCut i ∘ group) (fun v hv ↦ cut_good i v (hs v hv))
  have hp := cost_le_pushWeight graph cycleFive (part good w) (part_nonneg good w hw)
    group (fun u v huv hu hv ↦ good_hom u v huv (hs u hu) (hs v hv)) (cycleCut i)
  rw [← he] at hp
  change cost graph (part good w) (fixedCut i) ≤ cost cycleFive (groupMass w) (cycleCut i) at hp
  rw [cycle_costs] at hp
  exact (cost_le_part_plus_error graph w hw good core (fixedCut i) core_good (shield i)).trans
    (add_le_add hp le_rfl)

/-- The graph bound retains the full error term, with no closeness assumption. -/
theorem pentagon_error_bound (w : Node → ℝ) (hw : ∀ v, 0 ≤ w v) :
    ∃ i, 25 * cost graph w (fixedCut i) ≤
      (mass w - removedMass w) ^ 2 + 25 * removedMass w * outsideMass w := by
  have hx : ∀ i, 0 ≤ groupMass w i := by
    intro i
    unfold groupMass pushWeight
    apply sum_nonneg
    intro v _
    split_ifs <;> first | exact part_nonneg good w hw v | exact le_rfl
  obtain ⟨i, hi⟩ := five_cycle_error_bound (fun i ↦ cost graph w (fixedCut i))
    (groupMass w) (removedMass w * outsideMass w) hx (fixedCut_product_bound w hw)
  have hmass := group_mass_partition w
  refine ⟨i, ?_⟩
  have he : mass (groupMass w) = mass w - removedMass w := by linarith
  rw [he] at hi
  nlinarith

theorem pentagon_region_bound (w : Node → ℝ) (hw : ∀ v, 0 ≤ w v)
    (hr : 25 * outsideMass w + removedMass w ≤ 2 * mass w) :
    ∃ i, 25 * cost graph w (fixedCut i) ≤ mass w ^ 2 := by
  obtain ⟨i, hi⟩ := pentagon_error_bound w hw
  exact ⟨i, hi.trans (error_region_arithmetic _ _ _ (removed_nonneg w (fun v _ ↦ hw v)) hr)⟩

theorem pentagon_region_menu (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hr : 25 * outsideMass (weights a b z) + removedMass (weights a b z) ≤
      2 * (mass a + mass b + z)) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch a b z c ≤ (mass a + mass b + z) ^ 2 := by
  have hmass := mass_weights a b z
  obtain ⟨i, hi⟩ := pentagon_region_bound (weights a b z) (weights_nonneg a b z ha hb hz)
    (by simpa only [hmass] using hr)
  have hc := completedCost_le_coloring clebsch a b z hb (parentCut i)
    (fun v ↦ fixedCut i (some (v, true)))
  rw [fixedCut_coloring] at hc
  rw [hmass] at hi
  exact ⟨parentCut i, parentCut_menu i, by linarith⟩

/-- At most one thirteenth of the mass may lie outside the five core vertices.
All allocations within the core and among the other 28 vertices are allowed. -/
theorem pentagon_tube_menu (a b : Fin 16 → ℝ) (z : ℝ)
    (ha : ∀ v, 0 ≤ a v) (hb : ∀ v, 0 ≤ b v) (hz : 0 ≤ z)
    (hr : 13 * outsideMass (weights a b z) ≤ mass a + mass b + z) :
    ∃ c, AdaptiveMenu c ∧ 25 * completedCost clebsch a b z c ≤ (mass a + mass b + z) ^ 2 := by
  have hD := removed_le_outside (weights a b z) (weights_nonneg a b z ha hb hz)
  exact pentagon_region_menu a b z ha hb hz (by linarith)

theorem outsideMass_weights (a b : Fin 16 → ℝ) (z : ℝ) :
    outsideMass (weights a b z) = mass a + mass b - a 0 - a 1 - b 0 - b 1 := by
  have hc : mass (part core (weights a b z)) = a 0 + a 1 + b 0 + b 1 + z := by
    have he : part core (weights a b z) = weights
        (fun v ↦ (if v = 0 then a 0 else 0) + (if v = 1 then a 1 else 0))
        (fun v ↦ (if v = 0 then b 0 else 0) + (if v = 1 then b 1 else 0)) z := by
      funext v
      cases v with
      | none => simp [part, core, weights]
      | some p =>
        rcases p with ⟨v, q⟩
        cases q <;> by_cases h0 : v = 0 <;> by_cases h1 : v = 1 <;>
          simp_all [part, core, weights]
    rw [he, mass_weights]
    simp only [mass, sum_add_distrib, sum_ite_eq', mem_univ, ↓reduceIte]
    ring
  have h := part_mass_partition core (weights a b z)
  rw [hc, mass_weights] at h
  change a 0 + a 1 + b 0 + b 1 + z + outsideMass (weights a b z) = mass a + mass b + z at h
  linarith

def profileCount (i : Fin 5) (v : Node) : ℕ :=
  ∑ u, if graph.Adj v u ∧ fixedCut i u = fixedCut i v ∧ core u = true then 1 else 0

theorem profileCount_eq : ∀ i v, profileCount i v =
    if good v = true ∧ (group v = i ∨ group v = Fin.ofNat 5 (i.val + 1)) then 1 else 0 := by decide

theorem base_profile (i : Fin 5) (v : Node) :
    profile graph base (fixedCut i) v (fixedCut i v) =
      if good v = true ∧ (group v = i ∨ group v = Fin.ofNat 5 (i.val + 1)) then 1 else 0 := by
  have he : profile graph base (fixedCut i) v (fixedCut i v) = (profileCount i v : ℝ) := by
    unfold profile profileCount
    rw [Nat.cast_sum]
    apply sum_congr rfl
    intro u _
    by_cases ha : graph.Adj v u <;> by_cases hc : fixedCut i u = fixedCut i v <;>
      cases hb : core u <;> simp [base, ha, hc, hb]
  rw [he, profileCount_eq]
  split_ifs <;> norm_num

theorem variation_eq (d : Node → ℝ) (i : Fin 5) :
    variation d i = groupMass d i + groupMass d (Fin.ofNat 5 (i.val + 1)) := by
  have hn : i ≠ Fin.ofNat 5 (i.val + 1) := by fin_cases i <;> decide
  simp only [variation, linearCost, base_profile, groupMass, pushWeight, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  by_cases hi : group v = i <;> by_cases hj : group v = Fin.ofNat 5 (i.val + 1)
  · exact False.elim (hn (hi.symm.trans hj))
  all_goals cases hg : good v <;> simp [part, hi, hj, hg]
  all_goals
    intro h
    have hh := congrArg Fin.val h
    norm_num at hh
    omega

/-- An exact rational certificate for the five linear inequalities. -/
theorem variation_sum (d : Node → ℝ) :
    (∑ i, variation d i) = 2 * (mass d - removedMass d) := by
  have hm := group_mass_partition d
  have he : (∑ i, variation d i) = 2 * mass (groupMass d) := by
    simp only [variation_eq, mass, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
    change (groupMass d 0 + groupMass d 1) + ((groupMass d 1 + groupMass d 2) +
      ((groupMass d 2 + groupMass d 3) + ((groupMass d 3 + groupMass d 4) +
      (groupMass d 4 + groupMass d 0)))) =
      2 * (groupMass d 0 + (groupMass d 1 + (groupMass d 2 + (groupMass d 3 + groupMass d 4))))
    ring
  linarith

theorem cyclic_flat_arithmetic (x : Fin 5 → ℝ) (D : ℝ) (hD : 0 ≤ D)
    (hm : mass x + D = 0) (h : ∀ i, 0 ≤ x i + x (Fin.ofNat 5 (i.val + 1))) :
    D = 0 ∧ ∀ i, x i = 0 := by
  have h0 := h 0
  have h1 := h 1
  have h2 := h 2
  have h3 := h 3
  have h4 := h 4
  change 0 ≤ x 0 + x 1 at h0
  change 0 ≤ x 1 + x 2 at h1
  change 0 ≤ x 2 + x 3 at h2
  change 0 ≤ x 3 + x 4 at h3
  change 0 ≤ x 4 + x 0 at h4
  have hm' : x 0 + x 1 + x 2 + x 3 + x 4 + D = 0 := by
    simpa [mass, Fin.sum_univ_succ, add_assoc] using hm
  have hd : D = 0 := by linarith
  have e0 : x 0 + x 1 = 0 := by linarith
  have e1 : x 1 + x 2 = 0 := by linarith
  have e2 : x 2 + x 3 = 0 := by linarith
  have e3 : x 3 + x 4 = 0 := by linarith
  have e4 : x 4 + x 0 = 0 := by linarith
  refine ⟨hd, ?_⟩
  intro i
  fin_cases i
  · change x 0 = 0; linarith
  · change x 1 = 0; linarith
  · change x 2 = 0; linarith
  · change x 3 = 0; linarith
  · change x 4 = 0; linarith

/-- The whole feasible cone for the five selected cuts, with no box bounds
on directions: precisely the redistributions within the five good classes. -/
theorem flat_cone (d : Node → ℝ) (hm : mass d = 0)
    (hd : ∀ v, core v = false → 0 ≤ d v) :
    (∀ i, 0 ≤ variation d i) ↔
      (∀ v, good v = false → d v = 0) ∧ (∀ i, groupMass d i = 0) := by
  constructor
  · intro h
    have hmass := group_mass_partition d
    obtain ⟨hD, hx⟩ := cyclic_flat_arithmetic (groupMass d) (removedMass d)
      (removed_nonneg d hd) (by linarith) (by intro i; simpa [variation_eq] using h i)
    refine ⟨?_, hx⟩
    intro v hv
    have hb : ∀ u, 0 ≤ part (fun u ↦ !(good u)) d u := by
      intro u
      cases hu : good u
      · have hc : core u = false := by
          cases hc : core u
          · rfl
          · have h := core_good u hc
            simp [hu] at h
        simpa [part, hu] using hd u hc
      · simp [part, hu]
    have hv' := single_le_sum (fun u _ ↦ hb u) (mem_univ v)
    change part (fun u ↦ !(good u)) d v ≤ removedMass d at hv'
    rw [hD] at hv'
    have hn := hb v
    simp only [part, hv, Bool.not_false, ↓reduceIte] at hv' hn
    linarith
  · rintro ⟨_, hx⟩ i
    rw [variation_eq, hx, hx]
    norm_num

theorem groupMass_add_scale (w d : Node → ℝ) (t : ℝ) (i : Fin 5) :
    groupMass (fun v ↦ w v + t * d v) i = groupMass w i + t * groupMass d i := by
  simp only [groupMass, pushWeight, mul_sum, ← sum_add_distrib]
  apply sum_congr rfl
  intro v _
  by_cases hi : group v = i <;> cases hg : good v <;> simp [part, hi, hg]

theorem base_group_count : ∀ i : Fin 5,
    (∑ v : Node, if core v = true ∧ group v = i then (1 : ℕ) else 0) = 1 := by decide

theorem groupMass_base (i : Fin 5) : groupMass base i = 1 := by
  have h := base_group_count i
  have he : groupMass base i =
      ((∑ v : Node, if core v = true ∧ group v = i then (1 : ℕ) else 0) : ℝ) := by
    simp only [groupMass, pushWeight]
    apply sum_congr rfl
    intro v _
    by_cases hi : group v = i <;> cases hc : core v <;> cases hg : good v <;>
      simp [part, base, hi, hc, hg]
    have hh := core_good v hc
    simp [hg] at hh
  rw [he]
  exact_mod_cast h

theorem base_cost (i : Fin 5) : cost graph base (fixedCut i) = 1 := by
  have h := linear_self graph base (fixedCut i)
  change variation base i = 2 * cost graph base (fixedCut i) at h
  rw [variation_eq, groupMass_base, groupMass_base] at h
  linarith

/-- Every feasible point on a flat ray fits the bound, including the exact
quadratic terms. No infinitesimal or sampling assumption remains. -/
theorem flat_ray_bound (d : Node → ℝ) (t : ℝ)
    (hbad : ∀ v, good v = false → d v = 0) (hx : ∀ i, groupMass d i = 0)
    (hw : ∀ v, 0 ≤ base v + t * d v) :
    ∀ i, cost graph (fun v ↦ base v + t * d v) (fixedCut i) ≤ 1 := by
  have hD : removedMass (fun v ↦ base v + t * d v) = 0 := by
    unfold removedMass mass
    apply sum_eq_zero
    intro v _
    cases hg : good v
    · have hc : core v = false := by
        cases hc : core v
        · rfl
        · have h := core_good v hc
          simp [hg] at h
      simp [part, hg, base, hc, hbad v hg]
    · simp [part, hg]
  intro i
  have h := fixedCut_product_bound (fun v ↦ base v + t * d v) hw i
  simpa [hD, groupMass_add_scale, groupMass_base, hx] using h

/-- First-order non-improvement leads to an exact bound along every feasible
point of that direction, after the cone characterization is applied. -/
theorem nondecreasing_direction_bound (d : Node → ℝ) (t : ℝ)
    (hm : mass d = 0) (hd : ∀ v, core v = false → 0 ≤ d v)
    (hv : ∀ i, 0 ≤ variation d i)
    (hw : ∀ v, 0 ≤ base v + t * d v) :
    ∀ i, cost graph (fun v ↦ base v + t * d v) (fixedCut i) ≤ 1 := by
  obtain ⟨hbad, hx⟩ := (flat_cone d hm hd).mp hv
  exact flat_ray_bound d t hbad hx hw

end
end Erdos.P23.MycielskiPentagon
