# Algorithm statistics: FNV-1a

Statistical experiments that explain **why FNV-1a is built from XOR and an odd
multiply**, **what actually constrains its constants**, and **where its
statistical weaknesses are**. Every figure is an SVG; there is no Manim, no
video and no PDF output.

```
report/hash-function-fnv1a.typ / report/hash-function-fnv1a.pdf   Typst academic report (English, black background)
report/REPORT.md             Markdown findings with all SVG figures and numbers
figures/fnv1a/*.svg          plotted figures (15 files)
results/fnv1a/*.json         raw numbers behind every figure
src/viz/core.py              bit-exact FNV-1a model + variants + metrics
src/viz/style.py             3b1b-style black canvas, serif + CM math, SVG writer
src/viz/experiments/*.py     one script per experiment
src/viz/report.py            runs every experiment, writes REPORT.md
```

## Run

```sh
cd algorithm/visualize
uv sync
uv run python -m viz.report
typst compile --root . report/hash-function-fnv1a.typ report/hash-function-fnv1a.pdf
```

Individual experiment:

```sh
uv run python -m viz.experiments.a1_ablation
uv run python -m viz.experiments.a2_linearity
uv run python -m viz.experiments.a3_diffusion
uv run python -m viz.experiments.b1_odd_multiplier
uv run python -m viz.experiments.b2_multiplier_shape
uv run python -m viz.experiments.b3_primality
uv run python -m viz.experiments.b4_offset_basis
uv run python -m viz.experiments.c1_low_bits
uv run python -m viz.experiments.c2_buckets
uv run python -m viz.experiments.c3_length_avalanche
```

## Typography and output

- Text uses DejaVu Serif; all math uses matplotlib's built-in Computer Modern
  mathtext (`mathtext.fontset = "cm"`), so no external LaTeX install is needed.
- Figures use a black canvas and the classic Manim / 3b1b accent palette.
- `save_svg` writes only `.svg` (vector paths for text, deterministic hashsalt).
- Set `VIZ_PNG=1` during development to additionally write preview PNGs to
  `/tmp/opencode/preview/`; nothing else writes raster output.

## Experiments

| ID | Question | Figures |
| --- | --- | --- |
| A1 | What do XOR and multiply each contribute? Operation ablation, avalanche matrix, order sensitivity | `A1_ablation_heatmaps.svg`, `A1_operation_summary.svg` |
| A2 | GF(2) linearity and algebraic degree over complete 1-byte / 2-byte domains | `A2_linearity.svg`, `A2_algebraic_degree.svg` |
| A3 | Diffusion cone, last-byte weakness, FNV-1 vs FNV-1a order | `A3_last_byte_weakness.svg`, `A3_multiply_diffusion.svg` |
| B1 | Why the multiplier must be odd: bijectivity and kernel size mod 2^64 | `B1_odd_multiplier.svg` |
| B2 | Multiplier bit-length and popcount: cost vs per-round diffusion | `B2_multiplier_avalanche_by_length.svg`, `B2_multiplier_cost_vs_diffusion.svg` |
| B3 | Is primality needed? Prime vs low-bit-matched odd composite pairs | `B3_prime_vs_composite.svg` |
| B4 | Offset basis: zero seed failure vs ordinary non-zero seeds | `B4_offset_basis.svg` |
| C1 | Exact low-bit parity law and output-bit avalanche bias | `C1_low_bit_structure.svg` |
| C2 | Bucket reduction: low bits, high bits, prime modulus, finalizer; birthday curves | `C2_bucket_strategies.svg`, `C2_birthday_collision.svg` |
| C3 | Avalanche saturation as key length grows; finalizer effect | `C3_avalanche_vs_length.svg` |

The model is validated against the five known-answer vectors from
`../.classroom/02-hash-functions.md` before any experiment runs.

## Typst report

`report/hash-function-fnv1a.typ` is the full English report on a black canvas.
Its visual rules and helpers live separately in `report/style.typ`; algorithm
pseudocode uses the community package `@preview/lovelace:0.3.1`. Compile with:

```sh
cd algorithm/visualize/report
typst compile --root .. hash-function-fnv1a.typ hash-function-fnv1a.pdf
```

## Interactive A1 explorer

`app.py` is a minimal Flask viewer for `A1_ablation_heatmaps.svg`:

```sh
uv run python app.py
# open http://127.0.0.1:5000
```

It embeds the SVG inline and lets you zoom with the mouse wheel, pan by
dragging, and click any matrix cell. Clicking a cell calls `/api/a1` and shows
a concrete 8-byte example sample: the original and flipped message bytes,
both hashes, their XOR difference, the changed output bits, and whether the
selected output bit flips (with previous/next sample buttons). All examples
come from the exact deterministic 64-sample set used to compute the matrix.

## Key corrections produced by the experiments

- `popcount(FNV_PRIME) = 7`, not 12. The FNV multiplier is **sparser** than a
  typical random 41-bit odd constant (popcount about 20), which makes it cheap
  as shift-adds but slower to diffuse per round.
- Primality is **not** a hard constraint modulo `2^64`: every odd number is
  invertible. When low-bit structure is matched, prime and composite pairs have
  identical low-bit bucket counts and no significant avalanche difference.
- The offset basis only needs to be non-zero; its exact value is a published
  convention and sits in the middle of the random non-zero seed cloud.
