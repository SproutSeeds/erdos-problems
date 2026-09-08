import P23WeightedNeighborhood
import P23FullStatement

/-!
# A complete conditional Mycielski recurrence route to Problem 23

Every finite triangle-free graph embeds into the recursive templates.
Weighted bounds pull back along arbitrary graph homomorphisms. Therefore
an all-weight bound for every template, or a recurrence preserving those
bounds, reaches the exact unrestricted Problem 23 contract. The recurrence
is an explicit hypothesis throughout and is not proved in this module.

Universality of Mycielski graphs is known in the literature; this module
formalizes the construction and its quantitative connection to our contract.
-/

set_option autoImplicit false

namespace Erdos.P23.MycielskiTemplate

open Finset SimpleGraph
open Erdos.P23.WeightedNeighborhood
noncomputable section
open scoped Classical

def TriangleFree {V : Type} (G : SimpleGraph V) : Prop :=
  ∀ r u v, G.Adj u v → G.Adj r u → ¬G.Adj r v

def mycAdj {V : Type} (G : SimpleGraph V) : Option (V × Bool) → Option (V × Bool) → Prop
  | none, none => False
  | none, some (_, b) => b = true
  | some (_, b), none => b = true
  | some (u, b), some (v, c) => G.Adj u v ∧ ¬(b = true ∧ c = true)

def myc {V : Type} (G : SimpleGraph V) : SimpleGraph (Option (V × Bool)) where
  Adj := mycAdj G
  symm := by
    intro u v h
    cases u <;> cases v <;> simp_all [mycAdj, G.adj_comm, and_comm]
  loopless := by
    intro v
    cases v <;> simp [mycAdj]

theorem myc_triangle_free {V : Type} (G : SimpleGraph V) (ht : TriangleFree G) :
    TriangleFree (myc G) := by
  intro r u v huv hru hrv
  cases r <;> cases u <;> cases v <;> simp_all [myc, mycAdj]
  exact ht _ _ _ huv.1 hru.1 hrv.1

def Vertex : ℕ → Type
  | 0 => Fin 0
  | n + 1 => Option (Vertex n × Bool)

instance vertexFintype (n : ℕ) : Fintype (Vertex n) := by
  induction n with
  | zero => exact inferInstanceAs (Fintype (Fin 0))
  | succ n ih =>
    letI := ih
    exact inferInstanceAs (Fintype (Option (Vertex n × Bool)))

def graph : (n : ℕ) → SimpleGraph (Vertex n)
  | 0 => ⊥
  | n + 1 => myc (graph n)

theorem graph_triangle_free (n : ℕ) : TriangleFree (graph n) := by
  induction n with
  | zero => intro r; exact Fin.elim0 r
  | succ n ih => exact myc_triangle_free (graph n) ih

/-- The recursive Mycielski templates contain every finite triangle-free
graph as an induced subgraph. The weighted square bound is a separate goal. -/
theorem exists_induced_embedding (n : ℕ) (G : SimpleGraph (Fin n)) (ht : TriangleFree G) :
    ∃ f : Fin n → Vertex n, Function.Injective f ∧
      ∀ u v, (graph n).Adj (f u) (f v) ↔ G.Adj u v := by
  induction n with
  | zero =>
    exact ⟨Fin.elim0, (fun v ↦ Fin.elim0 v), fun v ↦ Fin.elim0 v⟩
  | succ n ih =>
    let H : SimpleGraph (Fin n) := G.comap Fin.succ
    have hH : TriangleFree H := by
      intro r u v huv hru hrv
      exact ht r.succ u.succ v.succ huv hru hrv
    obtain ⟨f, hinj, hrel⟩ := ih H hH
    let lift : Fin (n + 1) → Vertex (n + 1) :=
      Fin.cases none (fun v ↦ some (f v, decide (G.Adj 0 v.succ)))
    have hlinj : Function.Injective lift := by
      intro u v h
      cases u using Fin.cases <;> cases v using Fin.cases <;> simp [lift] at h ⊢
      exact hinj (congrArg Prod.fst (Option.some.inj h))
    refine ⟨lift, hlinj, ?_⟩
    intro u v
    cases u using Fin.cases with
    | zero =>
      cases v using Fin.cases with
      | zero => simp [lift, graph, myc]
      | succ v => simp [lift, graph, myc, mycAdj]
    | succ u =>
      cases v using Fin.cases with
      | zero => simp [lift, graph, myc, mycAdj, G.adj_comm]
      | succ v =>
        change ((graph n).Adj (f u) (f v) ∧
          ¬(decide (G.Adj 0 u.succ) = true ∧ decide (G.Adj 0 v.succ) = true)) ↔
            G.Adj u.succ v.succ
        rw [hrel]
        simp only [H, comap_adj, decide_eq_true_eq]
        constructor
        · exact And.left
        · intro huv
          exact ⟨huv, fun h ↦ ht 0 u.succ v.succ huv h.1 h.2⟩

/-- The weighted square bound, with zero weights allowed. -/
def WeightedBound {V : Type} [Fintype V] (G : SimpleGraph V) : Prop :=
  ∀ a : V → ℝ, (∀ v, 0 ≤ a v) →
    ∃ c : V → Bool, 25 * (orderedMono G a c / 2) ≤ mass a ^ 2

def pushWeight {V W : Type} [Fintype V] (f : V → W) (a : V → ℝ) (w : W) : ℝ :=
  ∑ v, if f v = w then a v else 0

theorem pushWeight_sum {V W : Type} [Fintype V] [Fintype W]
    (f : V → W) (a : V → ℝ) (k : W → ℝ) :
    (∑ w, pushWeight f a w * k w) = ∑ v, a v * k (f v) := by
  simp only [pushWeight, sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro v _
  simp [ite_mul, eq_comm]

theorem pushWeight_mass {V W : Type} [Fintype V] [Fintype W]
    (f : V → W) (a : V → ℝ) : mass (pushWeight f a) = mass a := by
  simpa [mass] using pushWeight_sum f a (fun _ ↦ 1)

/-- Any weighted square-bound theorem pulls back along a graph homomorphism.
Noninjective fibers are aggregated; missing source edges only decrease cost. -/
theorem weightedBound_of_hom {V W : Type} [Fintype V] [Fintype W]
    (G : SimpleGraph V) (H : SimpleGraph W) (f : V → W)
    (hf : ∀ u v, G.Adj u v → H.Adj (f u) (f v))
    (hH : WeightedBound H) : WeightedBound G := by
  intro a ha
  have hb : ∀ w, 0 ≤ pushWeight f a w := by
    intro w
    exact sum_nonneg (fun v _ ↦ by split_ifs <;> first | exact ha v | rfl)
  obtain ⟨c, hc⟩ := hH (pushWeight f a) hb
  let K : W → W → ℝ := fun u v ↦ if c u = c v ∧ H.Adj u v then 1 else 0
  have hterm (u v : W) : monoTerm H (pushWeight f a) c u v =
      pushWeight f a u * (pushWeight f a v * K u v) := by
    by_cases he : H.Adj u v <;> by_cases heq : c u = c v <;>
      simp [monoTerm, edgeTerm, K, he, heq]
  have heq : orderedMono H (pushWeight f a) c =
      ∑ u, ∑ v, a u * (a v * K (f u) (f v)) := by
    calc
      _ = ∑ u, pushWeight f a u * (∑ v, pushWeight f a v * K u v) := by
        simp only [orderedMono, hterm, mul_sum]
      _ = ∑ u, a u * (∑ v, pushWeight f a v * K (f u) v) :=
        pushWeight_sum f a (fun u ↦ ∑ v, pushWeight f a v * K u v)
      _ = _ := by simp only [pushWeight_sum, mul_sum]
  have hcost : orderedMono G a (c ∘ f) ≤ orderedMono H (pushWeight f a) c := by
    rw [heq]
    apply sum_le_sum
    intro u _
    apply sum_le_sum
    intro v _
    by_cases he : G.Adj u v
    · by_cases heq : c (f u) = c (f v) <;>
        simp [monoTerm, edgeTerm, Function.comp_apply, he, heq, K, hf u v he]
    · have hk : 0 ≤ K (f u) (f v) := by simp only [K]; split_ifs <;> norm_num
      have hpos := mul_nonneg (ha u) (mul_nonneg (ha v) hk)
      simpa [monoTerm, edgeTerm, he] using hpos
  rw [pushWeight_mass] at hc
  exact ⟨c ∘ f, by linarith⟩

/-- A weighted theorem for every recursive template would cover every finite
triangle-free graph, by the explicit induced embeddings above. -/
theorem weightedBound_of_template_bounds
    (hb : ∀ n, WeightedBound (graph n))
    {V : Type} [Fintype V] (G : SimpleGraph V) (ht : TriangleFree G) :
    WeightedBound G := by
  let e : V ≃ Fin (Fintype.card V) := Fintype.equivFin V
  let H : SimpleGraph (Fin (Fintype.card V)) := G.comap e.symm
  have hH : TriangleFree H := by
    intro r u v huv hru hrv
    exact ht (e.symm r) (e.symm u) (e.symm v) huv hru hrv
  obtain ⟨f, _, hrel⟩ := exists_induced_embedding (Fintype.card V) H hH
  apply weightedBound_of_hom G (graph (Fintype.card V)) (fun v ↦ f (e v)) ?_
    (hb (Fintype.card V))
  intro u v huv
  apply (hrel (e u) (e v)).mpr
  simpa [H] using huv

theorem problem23_of_weightedBound {V : Type} [Fintype V]
    (n : ℕ) (hcard : Fintype.card V = 5 * n) (G : SimpleGraph V)
    (hb : WeightedBound G) :
    ∃ H : SimpleGraph V, H ≤ G ∧ H.IsBipartite ∧ #(G.edgeFinset \ H.edgeFinset) ≤ n ^ 2 := by
  obtain ⟨c, hc⟩ := hb (fun _ ↦ 1) (fun _ ↦ by norm_num)
  rw [orderedMono_one] at hc
  simp only [mass, sum_const, card_univ, nsmul_eq_mul, mul_one, hcard,
    Nat.cast_mul, Nat.cast_ofNat] at hc
  have hreal : (Erdos.P23.MaxCut.edgeCount (Erdos.P23.MaxCut.monochromaticGraph G c) : ℝ) ≤
      (n : ℝ) ^ 2 := by nlinarith
  have hnat : Erdos.P23.MaxCut.edgeCount (Erdos.P23.MaxCut.monochromaticGraph G c) ≤ n ^ 2 := by
    exact_mod_cast hreal
  refine ⟨Erdos.P23.MaxCut.crossingGraph G c, (fun _ _ h ↦ h.1),
    Erdos.P23.MaxCut.crossingGraph_isBipartite G c, ?_⟩
  rw [← Set.ncard_coe_finset]
  simp only [coe_sdiff, SimpleGraph.coe_edgeFinset]
  have hdiff : G.edgeSet \ (Erdos.P23.MaxCut.crossingGraph G c).edgeSet =
      (Erdos.P23.MaxCut.monochromaticGraph G c).edgeSet := by
    ext e
    induction e using Sym2.inductionOn with
    | _ u v =>
      simp only [Set.mem_diff, SimpleGraph.mem_edgeSet,
        Erdos.P23.MaxCut.crossingGraph_adj, Erdos.P23.MaxCut.monochromaticGraph_adj]
      tauto
  rw [hdiff]
  exact hnat

/-- Complete closure to the unrestricted Problem 23 contract. The template
inequality remains an explicit unproved hypothesis. -/
theorem fullStatement_of_template_bounds (hb : ∀ n, WeightedBound (graph n)) :
    Erdos.P23.Full.FullStatement := by
  intro n V _ hcard G htriangle
  apply problem23_of_weightedBound n hcard G
  apply weightedBound_of_template_bounds hb G
  intro r u v huv hru hrv
  exact htriangle {r, u, v} (SimpleGraph.is3Clique_triple_iff.mpr ⟨hru, hrv, huv⟩)

theorem empty_template_bound : WeightedBound (graph 0) := by
  intro a _ha
  have hz : orderedMono (graph 0) a (fun _ ↦ false) = 0 := by
    apply sum_eq_zero
    intro v _
    exact Fin.elim0 v
  exact ⟨fun _ ↦ false, by rw [hz]; simpa using sq_nonneg (mass a)⟩

/-- A recurrence for all nonnegative weightings of this single sequence
would settle Problem 23. This theorem does not assert the recurrence. -/
theorem fullStatement_of_recurrence
    (hstep : ∀ n, WeightedBound (graph n) → WeightedBound (graph (n + 1))) :
    Erdos.P23.Full.FullStatement := by
  apply fullStatement_of_template_bounds
  intro n
  induction n with
  | zero => exact empty_template_bound
  | succ n ih => exact hstep n ih

theorem vertex_card (n : ℕ) : Fintype.card (Vertex n) + 1 = 2 ^ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have he : Fintype.card (Vertex (n + 1)) = 2 * Fintype.card (Vertex n) + 1 := by
      change Fintype.card (Option (Vertex n × Bool)) = _
      simp [Nat.mul_comm]
    rw [he, pow_succ]
    omega

end
end Erdos.P23.MycielskiTemplate
