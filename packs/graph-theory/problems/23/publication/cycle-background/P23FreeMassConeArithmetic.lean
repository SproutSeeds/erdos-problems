import P23MycielskiFreeTwinMass

/-! Finite quadratic certificates for homogeneous free-twin-mass duals.
The number of outer rays and square terms is arbitrary. -/

set_option autoImplicit false

namespace Erdos.P23.FreeMassConeArithmetic

open Finset Erdos.P23.MycielskiFreeTwinMass
noncomputable section
open scoped Classical

variable {I K : Type} [Fintype I] [Fintype K]

def quad (P : I → I → ℝ) (a : I → ℝ) : ℝ := ∑ i, ∑ j, a i * a j * P i j

theorem quad_add (P Q : I → I → ℝ) (a : I → ℝ) :
    quad (fun i j ↦ P i j + Q i j) a = quad P a + quad Q a := by
  simp only [quad, mul_add, sum_add_distrib]

theorem quad_sub (P Q : I → I → ℝ) (a : I → ℝ) :
    quad (fun i j ↦ P i j - Q i j) a = quad P a - quad Q a := by
  simp only [quad, mul_sub, sum_sub_distrib]

theorem quad_scale (P : I → I → ℝ) (a : I → ℝ) (s : ℝ) :
    quad (fun i j ↦ s * P i j) a = s * quad P a := by
  simp only [quad, mul_sum]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro j _
  ring

theorem quad_outer (f g a : I → ℝ) :
    quad (fun i j ↦ f i * g j) a = (∑ i, a i * f i) * (∑ i, a i * g i) := by
  simp only [quad, sum_mul, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  apply sum_congr rfl
  intro j _
  ring

theorem quad_nonneg (N : I → I → ℝ) (a : I → ℝ)
    (hN : ∀ i j, 0 ≤ N i j) (ha : ∀ i, 0 ≤ a i) : 0 ≤ quad N a := by
  exact sum_nonneg (fun i _ ↦ sum_nonneg (fun j _ ↦
    mul_nonneg (mul_nonneg (ha i) (ha j)) (hN i j)))

theorem quad_gram (L : I → K → ℝ) (d : K → ℝ) (a : I → ℝ) :
    quad (fun i j ↦ ∑ k, L i k * d k * L j k) a =
      ∑ k, d k * (∑ i, a i * L i k) ^ 2 := by
  calc
    _ = ∑ i, ∑ j, ∑ k, a i * a j * (L i k * d k * L j k) := by
      simp only [quad, mul_sum]
    _ = ∑ i, ∑ k, ∑ j, a i * a j * (L i k * d k * L j k) := by
      apply sum_congr rfl
      intro i _
      rw [sum_comm]
    _ = ∑ k, ∑ i, ∑ j, a i * a j * (L i k * d k * L j k) := sum_comm
    _ = _ := by
      simp only [pow_two, sum_mul, mul_sum]
      apply sum_congr rfl
      intro k _
      apply sum_congr rfl
      intro i _
      apply sum_congr rfl
      intro j _
      ring

theorem quad_gram_add_nonneg (L : I → K → ℝ) (d : K → ℝ)
    (N : I → I → ℝ) (a : I → ℝ)
    (hd : ∀ k, 0 ≤ d k) (hN : ∀ i j, 0 ≤ N i j) (ha : ∀ i, 0 ≤ a i) :
    0 ≤ quad (fun i j ↦ (∑ k, L i k * d k * L j k) + N i j) a := by
  rw [quad_add, quad_gram]
  exact add_nonneg (sum_nonneg (fun k _ ↦ mul_nonneg (hd k) (sq_nonneg _)))
    (quad_nonneg N a hN ha)

theorem excess_matrix_identity (P : I → I → ℝ) (κ T a : I → ℝ) :
    quad (fun i j ↦ (T i * κ j + T j * κ i) / 2 - P i j - 25 * κ i * κ j / 4) a =
      -dualExcess (quad P a) (∑ i, a i * κ i) (∑ i, a i * T i) := by
  have he : (fun i j ↦ (T i * κ j + T j * κ i) / 2 - P i j - 25 * κ i * κ j / 4) =
      (fun i j ↦ (1 / 2 : ℝ) * (T i * κ j + κ i * T j) - P i j -
        (25 / 4 : ℝ) * (κ i * κ j)) := by
    funext i j
    ring
  rw [he, quad_sub, quad_sub, quad_scale, quad_add, quad_scale,
    quad_outer, quad_outer, quad_outer]
  unfold dualExcess
  ring

/-- A finite exact square-plus-monomial certificate proves the free-mass
dual inequality throughout the entire nonnegative cone, including faces. -/
theorem cone_excess_nonpos (P : I → I → ℝ) (κ T : I → ℝ)
    (L : I → K → ℝ) (d : K → ℝ) (N : I → I → ℝ)
    (hcoeff : ∀ i j, (T i * κ j + T j * κ i) / 2 - P i j - 25 * κ i * κ j / 4 =
      (∑ k, L i k * d k * L j k) + N i j)
    (hd : ∀ k, 0 ≤ d k) (hN : ∀ i j, 0 ≤ N i j)
    (a : I → ℝ) (ha : ∀ i, 0 ≤ a i) :
    dualExcess (quad P a) (∑ i, a i * κ i) (∑ i, a i * T i) ≤ 0 := by
  have h := quad_gram_add_nonneg L d N a hd hN ha
  have he := excess_matrix_identity P κ T a
  simp only [hcoeff] at he
  linarith

end
end Erdos.P23.FreeMassConeArithmetic
