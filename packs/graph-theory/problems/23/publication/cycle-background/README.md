# A weighted special case of Erdős Problem 23

This standalone Lean project proves the weighted cut bound for the Mycielski
lift of the Clebsch graph when the original weights have a uniform background
and an equal increment on one five-cycle. The apex and all sixteen twin weights
are arbitrary nonnegative reals. Full Problem 23 remains open.

## Statement

The Clebsch graph has vertices 0,...,15 and adjacency given by XOR in
{1,2,4,8,15}. In its Mycielski lift, `none` denotes the apex,
`some(v,false)` an original, and `some(v,true)` its twin.

Give every original vertex weight r, with an additional weight h on the cycle
(0,1,3,7,15). For all r,h,z>=0 and arbitrary nonnegative twin weights b, a cut
leaves monochromatic edge weight at most 1/25 of the square of the total
vertex weight. The apex has weight z. Total weight is 16r+5h+sum(b)+z.

The final declaration is `Erdos23.cycle_background_bound` in
[P23CycleBackgroundSubmission.lean](P23CycleBackgroundSubmission.lean).
Its statement is printed directly, using the public definitions in
[P23CycleBackgroundStatement.lean](P23CycleBackgroundStatement.lean).
The ordered sum has coefficient 25/2 because each undirected edge occurs twice.
Zero parameters, zero twin weights and all boundary cases are included.

## Reproduce

Install elan, then run these commands from this directory:

```sh
lake exe cache get
lake build
lake env lean P23CycleBackgroundSubmissionAudit.lean
python3 verify.py
python3 -O verify.py
```

The toolchain is Lean 4.26.0. The mathlib commit is
2df2f0150c275ad53cb3c90f7c98ec15a56a1a67, with all dependency revisions fixed in
lake-manifest.json. No local research checkout is required. Always run Lake
from this directory so elan selects the pinned toolchain.

`verify.py` reconstructs the graph, checks every ordinary branch on every cone
ray, checks all parent and nonnegative quadratic coefficients, and binds the
finite data to the Lean tables. It uses only Fraction arithmetic and explicit
checks that remain active under optimized Python. It also verifies the exact
public statement and the hashes of all 43 unchanged imported proof files.
The Lean build proves that the five closed cones cover every real parameter.

To compare with an upstream checkout, also run:

```sh
python3 verify.py --upstream-file /path/to/FormalConjectures/ErdosProblems/23.lean
```

Recorded results are in [VERIFICATION.json](VERIFICATION.json),
[AXIOM_AUDIT.txt](AXIOM_AUDIT.txt) and [EXACT_REPLAY.json](EXACT_REPLAY.json).

The public theorem audit allows only `propext`, `Classical.choice` and
`Quot.sound`. The proof closure contains no holes or custom axioms.
The proposed statement in Formal Conjectures links here as an external proof;
its own statement placeholder is not used by this proof project.

## Proof idea

Two distributions on parity cuts suffice. One uses all ten parity orientations
with equal probabilities. The other uses IDs 1,2,5,6,8 with equal probabilities.
Both have parent mean P=8r^2+5rh+h^2. The mixture depends on which of five closed
regions contains (r,h,z). Every twin column has a linear cap k on each region.
Writing the parameters in a nonnegative three-ray basis gives

    P + 25k^2/4 - (16r+5h+z)k = -sum_{i,j} N_ij x_i x_j <= 0,

with all entries of N nonnegative. Completing the twin colors gives the graph
bound for every nonnegative twin vector. The complete region and matrix
calculation is in [PROOF.md](PROOF.md).

## Provenance and scope

The 43 imported source files are an unchanged dependency closure from the
verified local research checkpoint, including one arithmetic dependency with
a different naming prefix. Their hashes are in PROVENANCE.json. Three small
modules expose the public definitions, prove exact alignment, and audit the
final theorem. Larger conditional results in imported files retain their
explicit hypotheses and do not assert a proof of full Problem 23.

Cody Mitchell directed the work. OpenAI Codex developed and formalized the
proof and prepared the verification and submission artifacts. No independent
expert review or publication novelty review is claimed. This project is
licensed under the included MIT license; mathlib has its own upstream license.
