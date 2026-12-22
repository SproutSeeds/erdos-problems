# Scope of the preprint

The quantitative question concerns all families on a ground set with exactly $n$ available elements. Three different sets with all pairwise intersections equal form a forbidden triple, including when the intersection is empty. The bound at $n=0$ is valid and the trivial maximum of one is sharper.

**Exact scope of the improvement.** Relative to Theorem 2 of [Della Fiore](https://doi.org/10.5281/zenodo.25411724), the multiplier changes from $n+1$ to $5/4$ for every $n\ge1$ in the three-petal case. Theorem B gives limiting upper bounds for fixed $k$. The paper supplies sufficient starting sizes for three petals only.

**Open questions.** The optimal exponential base, exact asymptotics, sharp constant multipliers and first possible starting sizes do not follow. The restriction $n\le3M$ in the rank application matters. Dropping it would require additional work. No result on the unrestricted sunflower conjecture follows here.

**Verification.** The Lean proofs establish Theorem A, including the weighted version, and its consequence for the forcing threshold. Other formalized estimates and the mathematical steps that still rely on the paper are mapped in the [companion](https://github.com/SproutSeeds/sunflower-lean/tree/erdos-857-v1.0.0). Automated checks establish neither original priority nor independent human review.
