import P23MaxCut
import GammaBicyclicArithmetic

/-!
# Graph-facing Gamma certificates for Erdős Problem 23

This file joins the `SimpleGraph` maximum-cut layer to the exact arithmetic
kernel.  It defines the squared-distance invariant and proves that two explicit
certificate formats imply the desired `Gamma ≤ N²` conclusion.  The
certificates expose precisely what the cited multiflow theorem and the
bicyclic signature argument must supply.

There are no custom axioms and no `sorry` declarations.
-/

namespace Erdos.P23.GammaCertificate

open Finset
open SimpleGraph
open Erdos.P23.MaxCut

variable {V : Type*}

/-- Graph distance evaluated on an unordered pair. -/
noncomputable def edgeDistance (B : SimpleGraph V) : Sym2 V → ℕ :=
  Sym2.lift ⟨fun u v ↦ B.dist u v, fun _ _ ↦ SimpleGraph.dist_comm⟩

@[simp]
theorem edgeDistance_mk (B : SimpleGraph V) (u v : V) :
    edgeDistance B s(u, v) = B.dist u v :=
  rfl

/-- The squared-distance invariant from the P23 source route. -/
noncomputable def gamma [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] : ℕ :=
  ∑ e ∈ M.edgeFinset, (edgeDistance B e + 1) ^ 2

/-- A uniform distance-four lower bound makes every Gamma summand at least 25. -/
theorem twentyFive_mul_card_le_gamma [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj]
    (hlower : ∀ ⦃u v⦄, M.Adj u v → 4 ≤ B.dist u v) :
    25 * #M.edgeFinset ≤ gamma B M := by
  classical
  calc
    25 * #M.edgeFinset = ∑ _e ∈ M.edgeFinset, 25 := by simp [Nat.mul_comm]
    _ ≤ ∑ e ∈ M.edgeFinset, (edgeDistance B e + 1) ^ 2 := by
      apply Finset.sum_le_sum
      intro e he
      induction e using Sym2.inductionOn with
      | _ u v =>
          have hadj : M.Adj u v := by
            simpa only [SimpleGraph.mem_edgeFinset, SimpleGraph.mem_edgeSet] using he
          have hd := hlower hadj
          simp only [edgeDistance_mk]
          nlinarith
    _ = gamma B M := rfl

/-- The lower bound specialized to the crossing/monochromatic decomposition of
a triangle-free graph. -/
theorem twentyFive_mul_monochromatic_le_gamma [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (htriangle : G.CliqueFree 3)
    (hconnected : (crossingGraph G colour).Connected) :
    25 * #(monochromaticGraph G colour).edgeFinset ≤
      gamma (crossingGraph G colour) (monochromaticGraph G colour) :=
  twentyFive_mul_card_le_gamma _ _ fun {u v} hadj ↦
    four_le_dist_of_monochromatic G colour htriangle hconnected (u := u) (v := v) hadj

/-- A routed certificate records the three scalar consequences of a feasible
unit-capacity multiflow that the Gamma argument actually consumes. -/
structure RoutedCertificate [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] (N : ℕ) : Prop where
  lower : ∀ e ∈ M.edgeFinset, 4 ≤ edgeDistance B e
  upper : ∀ e ∈ M.edgeFinset, edgeDistance B e + 3 ≤ N
  distanceSum : ∑ e ∈ M.edgeFinset, edgeDistance B e ≤ N + 1
  vertices : 8 ≤ N

/-- The routed certificate closes the squared Gamma inequality. -/
theorem gamma_le_of_routedCertificate [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] (N : ℕ)
    (cert : RoutedCertificate B M N) :
    gamma B M ≤ N ^ 2 := by
  classical
  let d : Sym2 V → ℤ := fun e ↦ edgeDistance B e
  by_cases hmany : 2 ≤ #M.edgeFinset
  · have h := Erdos.P23.GammaBicyclic.routed_many
      M.edgeFinset d (N : ℤ)
      (fun e he ↦ by
        change (4 : ℤ) ≤ (edgeDistance B e : ℤ)
        exact_mod_cast cert.lower e he)
      (fun e he ↦ by
        change (edgeDistance B e : ℤ) ≤ (N : ℤ) - 3
        have h := cert.upper e he
        have h' : (edgeDistance B e : ℤ) + 3 ≤ (N : ℤ) := by
          exact_mod_cast h
        omega)
      (by
        dsimp [d]
        exact_mod_cast cert.distanceSum)
      hmany
      (by exact_mod_cast cert.vertices)
    dsimp [gamma, d] at h ⊢
    exact_mod_cast h
  · have hcard : #M.edgeFinset ≤ 1 := by omega
    obtain hzero | hone := Nat.eq_zero_or_pos #M.edgeFinset
    · have hempty : M.edgeFinset = ∅ := Finset.card_eq_zero.mp hzero
      simp [gamma, hempty]
    · have hcardOne : #M.edgeFinset = 1 := by omega
      obtain ⟨e, he⟩ := Finset.card_eq_one.mp hcardOne
      have hupper := cert.upper e (by simp [he])
      have hupperInt : (edgeDistance B e : ℤ) ≤ (N : ℤ) - 3 := by
        have h' : (edgeDistance B e : ℤ) + 3 ≤ (N : ℤ) := by
          exact_mod_cast hupper
        omega
      have hsingle := Erdos.P23.GammaBicyclic.routed_single
        (edgeDistance B e : ℤ) (N : ℤ) (by positivity) hupperInt
      simp only [gamma, he, sum_singleton] at hsingle ⊢
      exact_mod_cast hsingle

/-- Data exposed by the shortest-edge deletion step in the unique-spindle
branch.  `selected` contains the three surviving signature demands; `other`
contains all remaining routed demands. -/
structure SpindleCertificate [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] (N : ℕ) where
  deleted : Sym2 V
  selected : Finset (Sym2 V)
  other : Finset (Sym2 V)
  r : ℕ
  edgePartition : M.edgeFinset = insert deleted (selected ∪ other)
  deleted_not_selected : deleted ∉ selected
  deleted_not_other : deleted ∉ other
  selected_disjoint_other : Disjoint selected other
  selected_card : #selected = 3
  deleted_distance : edgeDistance B deleted = r
  selected_lower : ∀ e ∈ selected, r ≤ edgeDistance B e
  selected_upper : ∀ e ∈ selected, edgeDistance B e + 3 ≤ N
  other_lower : ∀ e ∈ other, 4 ≤ edgeDistance B e
  other_upper : ∀ e ∈ other, edgeDistance B e + 3 ≤ N
  routed_sum :
    (∑ e ∈ selected, edgeDistance B e) +
      (∑ e ∈ other, edgeDistance B e) ≤ N + 1
  r_lower : 4 ≤ r

/-- The exact shortest-signature certificate implies `Gamma ≤ N²`. -/
theorem gamma_le_of_spindleCertificate [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] (N : ℕ)
    (cert : SpindleCertificate B M N) :
    gamma B M ≤ N ^ 2 := by
  classical
  let ds : Sym2 V → ℤ := fun e ↦ edgeDistance B e
  have hselectedBudget :
      3 * cert.r ≤ ∑ e ∈ cert.selected, edgeDistance B e := by
    calc
      3 * cert.r = ∑ _e ∈ cert.selected, cert.r := by
        simp [cert.selected_card, Nat.mul_comm]
      _ ≤ ∑ e ∈ cert.selected, edgeDistance B e := by
        exact Finset.sum_le_sum fun e he ↦ cert.selected_lower e he
  have hvertexBudget : 3 * cert.r ≤ N + 1 := by
    have hrouted := cert.routed_sum
    omega
  have harith := Erdos.P23.GammaBicyclic.spindle_aggregate
    cert.selected cert.other ds ds (N : ℤ) (cert.r : ℤ)
    cert.selected_card
    (fun e he ↦ by
      change (cert.r : ℤ) ≤ (edgeDistance B e : ℤ)
      exact_mod_cast cert.selected_lower e he)
    (fun e he ↦ by
      change (edgeDistance B e : ℤ) ≤ (N : ℤ) - 3
      have h := cert.selected_upper e he
      have h' : (edgeDistance B e : ℤ) + 3 ≤ (N : ℤ) := by
        exact_mod_cast h
      omega)
    (fun e he ↦ by
      change (4 : ℤ) ≤ (edgeDistance B e : ℤ)
      exact_mod_cast cert.other_lower e he)
    (fun e he ↦ by
      change (edgeDistance B e : ℤ) ≤ (N : ℤ) - 3
      have h := cert.other_upper e he
      have h' : (edgeDistance B e : ℤ) + 3 ≤ (N : ℤ) := by
        exact_mod_cast h
      omega)
    (by
      dsimp [ds]
      exact_mod_cast cert.routed_sum)
    (by exact_mod_cast cert.r_lower)
    (by
      have h : (3 : ℤ) * (cert.r : ℤ) ≤ (N : ℤ) + 1 := by
        exact_mod_cast hvertexBudget
      omega)
  have hdeletedUnion : cert.deleted ∉ cert.selected ∪ cert.other := by
    simp [cert.deleted_not_selected, cert.deleted_not_other]
  have hgammaSplit :
      gamma B M =
        (cert.r + 1) ^ 2 +
          (∑ e ∈ cert.selected, (edgeDistance B e + 1) ^ 2) +
          (∑ e ∈ cert.other, (edgeDistance B e + 1) ^ 2) := by
    rw [gamma, cert.edgePartition, sum_insert hdeletedUnion,
      sum_union cert.selected_disjoint_other, cert.deleted_distance]
    omega
  rw [hgammaSplit]
  dsimp [ds] at harith
  exact_mod_cast harith

/-- The two certificate branches consumed by the bicyclic human proof.  The
graph-theoretic layer must construct one of these values; from that point onward
the Gamma conclusion is entirely checked by Lean. -/
inductive ProofCertificate [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] (N : ℕ) : Prop where
  | routed (cert : RoutedCertificate B M N)
  | spindle (cert : SpindleCertificate B M N)

/-- Either explicit proof certificate closes the same squared-distance goal. -/
theorem gamma_le_of_proofCertificate [Fintype V] [DecidableEq V]
    (B M : SimpleGraph V) [DecidableRel M.Adj] (N : ℕ)
    (cert : ProofCertificate B M N) :
    gamma B M ≤ N ^ 2 := by
  cases cert with
  | routed cert => exact gamma_le_of_routedCertificate B M N cert
  | spindle cert => exact gamma_le_of_spindleCertificate B M N cert

/-- Once a Gamma certificate is available, the Erdős bound on a graph of
`5*n` vertices is immediate from the distance-four lower bound. -/
theorem problem23_bound_of_gamma [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (n : ℕ) (hvertices : Fintype.card V = 5 * n)
    (htriangle : G.CliqueFree 3)
    (hconnected : (crossingGraph G colour).Connected)
    (hgamma : gamma (crossingGraph G colour) (monochromaticGraph G colour) ≤
      (Fintype.card V) ^ 2) :
    #(monochromaticGraph G colour).edgeFinset ≤ n ^ 2 := by
  have hlower := twentyFive_mul_monochromatic_le_gamma
    G colour htriangle hconnected
  rw [hvertices] at hgamma
  nlinarith

/-- End-to-end Lean closure from an explicit routed-or-spindle certificate to
the `5*n`-vertex deletion bound.  What remains outside Lean is the unbounded
geometric construction of the certificate from cyclomatic number at most two. -/
theorem problem23_bound_of_proofCertificate [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (colour : V → Bool)
    (n : ℕ) (hvertices : Fintype.card V = 5 * n)
    (htriangle : G.CliqueFree 3)
    (hconnected : (crossingGraph G colour).Connected)
    (cert : ProofCertificate (crossingGraph G colour)
      (monochromaticGraph G colour) (Fintype.card V)) :
    #(monochromaticGraph G colour).edgeFinset ≤ n ^ 2 := by
  apply problem23_bound_of_gamma G colour n hvertices htriangle hconnected
  exact gamma_le_of_proofCertificate _ _ _ cert

end Erdos.P23.GammaCertificate
