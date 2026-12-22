# Finite and asymptotic bounds for families avoiding sunflowers

**Cody Mitchell · Preprint v1 · 21 December 2026**

[Read the paper](paper.pdf) · [TeX source](paper.tex) · [Lean and numerical companion](https://github.com/SproutSeeds/sunflower-lean/tree/erdos-857-v1.0.0) · [References](CITATION_LEDGER.md)

A sunflower here consists of distinct sets whose pairwise intersections all coincide. The common part may be empty. We ask how many subsets of a fixed set of $n$ points we can take without forming one. All set sizes can occur together.

## What changes

Write $s_k(n)$ for that maximum with $k$ petals. For three petals, put $c_3=1+(1-2/(3\sqrt3))^{1/3}$. Della Fiore's general upper bound is $(n+1)c_3^n$. Theorem A replaces $n+1$ by $5/4$ and gives a weighted inequality that can also be used when set sizes are restricted. This leaves the exponential base unchanged. The minimum size forcing three petals is $s_3(n)+1$.

For example, at $n=1000$ the previous general estimate had multiplier 1001. Theorem A gives 1.25. The finite method on page 13 gives a multiplier below 1.23730376. Each number is an upper estimate. Determining the actual maximum remains open.

| Three-petal multiplier below | Sufficient for every $n$ from |
| --- | ---: |
| 1.21 | 391,200 |
| 1.17 | 12,050,000 |
| 1.15 | 3,944,000,000 |
| 1.14302 | $7.46\times 10^{31}$ |

These are sufficient starting sizes. Theorem B also gives an eventual multiplier below 1.15105 for each fixed $k\ge3$ using the corresponding base from Della Fiore's Theorem 2.

## What is checked

- **Verified in Lean.** Both parts of Theorem A, the corresponding forcing bound, the finite covering argument, three-petal block and summation estimates, and equation (15) under its stated layer hypotheses.
- **Paper arguments.** The general-$k$ extension, limiting arguments, rank asymptotic and passage from a layer estimate to a threshold for all larger ground sets.
- **Exact arithmetic.** The [numerical companion](https://github.com/SproutSeeds/sunflower-lean/tree/erdos-857-v1.0.0/numerics) gives rational and directed-rounding checks, including two evaluations of the four thresholds.

The three-petal estimate sharpens an upper bound for [problem 857](https://www.erdosproblems.com/857). The exponential existence result already has a proof. The exact asymptotic formula and the unrestricted-ground-set question in [problem 20](https://www.erdosproblems.com/20) are outside this result. The paper and code were developed with substantial AI assistance. Independent human review and public priority remain open.

## Reproduction and citation

Run `bash build.sh` with pdfLaTeX and the packages listed in [paper.tex](paper.tex). The script builds twice in a temporary directory. An identical TeX installation should reproduce the PDF. Versions of TeX and fonts can affect the file hash. Use the companion's `verify.sh` and `replay.sh` for the mathematics.

Cody Mitchell. *Finite and asymptotic bounds for families avoiding sunflowers*. Preprint v1, December 2026. [Versioned PDF](https://github.com/SproutSeeds/erdos-problems/blob/erdos-857-v1.0.0/paper/problems/857/finite-bounds-v1/paper.pdf).

The preprint and its TeX source are provided under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The Lean and numerical companion has its own Apache 2.0 license.
