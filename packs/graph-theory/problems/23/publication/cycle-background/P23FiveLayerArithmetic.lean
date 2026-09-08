import Mathlib.Tactic

/-!
# Five-layer arithmetic for Erdős Problem 23

This file certifies the sharp arithmetic step in the separated-neighbourhood
case. Five nonnegative layer masses sum to `N`, and a quantity bounded by all
five cyclic adjacent products is at most `N^2/25`.
-/

namespace Erdos.P23.FiveLayer

private theorem pair_sum_large_of_product_large
    (x y N : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) (hN : 0 ≤ N)
    (hproduct : N ^ 2 < 25 * (x * y)) :
    2 * N < 5 * (x + y) := by
  by_contra hnot
  have hlinear : 5 * (x + y) ≤ 2 * N := le_of_not_gt hnot
  have hminus : 0 ≤ 2 * N - 5 * (x + y) := by linarith
  have hplus : 0 ≤ 2 * N + 5 * (x + y) := by positivity
  have hsquareOrder : 25 * (x + y) ^ 2 ≤ 4 * N ^ 2 := by
    nlinarith [mul_nonneg hminus hplus]
  have hamgm : 4 * (x * y) ≤ (x + y) ^ 2 := by
    nlinarith [sq_nonneg (x - y)]
  nlinarith

/-- If `m` is bounded by the five adjacent products around a five-cycle of
nonnegative masses whose sum is `N`, then `25*m <= N^2`. -/
theorem five_cycle_product_bound
    (a b c d e m N : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) (he : 0 ≤ e)
    (hN : 0 ≤ N)
    (hsum : a + b + c + d + e = N)
    (hab : m ≤ a * b)
    (hbc : m ≤ b * c)
    (hcd : m ≤ c * d)
    (hde : m ≤ d * e)
    (hea : m ≤ e * a) :
    25 * m ≤ N ^ 2 := by
  by_contra hnot
  have hmain : N ^ 2 < 25 * m := lt_of_not_ge hnot
  have habProduct : N ^ 2 < 25 * (a * b) := by nlinarith
  have hbcProduct : N ^ 2 < 25 * (b * c) := by nlinarith
  have hcdProduct : N ^ 2 < 25 * (c * d) := by nlinarith
  have hdeProduct : N ^ 2 < 25 * (d * e) := by nlinarith
  have heaProduct : N ^ 2 < 25 * (e * a) := by nlinarith
  have habSum := pair_sum_large_of_product_large a b N ha hb hN habProduct
  have hbcSum := pair_sum_large_of_product_large b c N hb hc hN hbcProduct
  have hcdSum := pair_sum_large_of_product_large c d N hc hd hN hcdProduct
  have hdeSum := pair_sum_large_of_product_large d e N hd he hN hdeProduct
  have heaSum := pair_sum_large_of_product_large e a N he ha hN heaProduct
  linarith

end Erdos.P23.FiveLayer
