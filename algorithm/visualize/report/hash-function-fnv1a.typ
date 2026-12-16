#set page(
  paper: "a4",
  fill: rgb("#000000"),
  margin: (x: 2.05cm, top: 1.75cm, bottom: 2.0cm),
  footer: context align(
    center,
    text(fill: rgb("#6b6b6b"), size: 8pt)[
      FNV-1a statistical report · #counter(page).display("1 / 1")
    ],
  ),
)

#set text(
  font: "New Computer Modern",
  size: 10.3pt,
  fill: rgb("#ECECEC"),
  lang: "en",
)
#show math.equation: set text(font: "New Computer Modern Math")
#set par(justify: true, leading: 0.72em, spacing: 1.15em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): set text(
  size: 16pt,
  fill: rgb("#58C4DD"),
  weight: "regular",
)
#show heading.where(level: 2): set text(
  size: 12.3pt,
  fill: rgb("#ECECEC"),
  weight: "regular",
)
#show heading.where(level: 1): it => block(
  above: 1.35em,
  below: 0.65em,
  it,
)
#show heading.where(level: 2): it => block(
  above: 1.05em,
  below: 0.45em,
  it,
)
#show raw: set text(font: "DejaVu Sans Mono", size: 8.5pt, fill: rgb("#ECECEC"))
#show raw.where(block: true): set block(
  fill: rgb("#0c0c0c"),
  stroke: 0.5pt + rgb("#2a2a2a"),
  inset: 9pt,
  radius: 2pt,
)
#show table: set text(size: 8.8pt)
#show figure.caption: set text(size: 8.6pt, fill: rgb("#9A9A9A"))
#set figure(gap: 7pt)
#set table(inset: 4.2pt, stroke: 0.4pt + rgb("#2a2a2a"))

#let blue = rgb("#58C4DD")
#let gold = rgb("#F0AC5F")
#let green = rgb("#83C167")
#let yellow = rgb("#FFFF00")
#let red = rgb("#FC6255")
#let purple = rgb("#9A72AC")
#let muted = rgb("#9A9A9A")
#let faint = rgb("#666666")
#let panel = rgb("#0c0c0c")

#let defn(title, body) = block(
  width: 100%,
  fill: panel,
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.5pt + blue),
  above: 0.8em,
  below: 0.8em,
)[*Definition* (#text(fill: blue)[#title]). #body]

#let prop(title, body) = block(
  width: 100%,
  fill: panel,
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.5pt + gold),
  above: 0.8em,
  below: 0.8em,
)[*Proposition* (#text(fill: gold)[#title]). #body]

#let note(title, body) = block(
  width: 100%,
  fill: panel,
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.5pt + green),
  above: 0.8em,
  below: 0.8em,
)[*#title.* #body]

#let callout(body) = block(
  width: 100%,
  fill: rgb("#080808"),
  inset: (x: 10pt, y: 7pt),
  radius: 2pt,
  stroke: 0.5pt + rgb("#2a2a2a"),
  above: 0.6em,
  below: 0.6em,
  body,
)

#let fig(path, caption, width: 100%) = figure(
  image(path, width: width),
  caption: caption,
  placement: auto,
)

#align(center)[
  #text(size: 8.4pt, fill: muted, tracking: 0.12em)[
    REPRODUCIBLE STATISTICAL ANALYSIS · ALGORITHM PLAYGROUND
  ]
  #v(0.55em)
  #text(size: 21.5pt, fill: rgb("#ECECEC"))[
    Statistical Anatomy of FNV-1a
  ]
  #v(0.35em)
  #text(size: 12pt, fill: blue)[
    Why XOR, why an odd sparse multiplier, and where uniformity fails
  ]
  #v(0.55em)
  #text(size: 9.2pt, fill: muted)[
    English report · Typst edition · black canvas · December 2026
  ]
]
#v(0.9em)

#block(
  width: 100%,
  fill: panel,
  inset: 11pt,
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
)[
  *Abstract.* FNV-1a is a widely used non-cryptographic 64-bit hash function
  defined by $h_0 = c$ and $h_i = p (h_(i-1) xor b_i) mod 2^64$, with fixed
  offset basis $c$ and odd prime $p$. This report isolates the statistical and
  algebraic mechanisms behind its design through ten reproducible experiments.
  Operation ablation, exhaustive Boolean-domain analysis, bit-level diffusion
  measurements, multiplicative algebra, paired primality controls, seed
  ensembles, bucket-uniformity tests, and birthday-collision curves show:
  (i) XOR supplies GF(2)-linear input mixing but no bit-position movement or
  nonlinearity; (ii) multiplication by an odd constant is a triangular
  automorphism of $ZZ \/ 2^64 ZZ$ whose carries create nonlinearity and
  upward diffusion; (iii) applying XOR before multiplication is essential for
  final-byte diffusion; (iv) the FNV prime has bit length 41 and Hamming
  weight 7, so it is a *sparse* multiplier—cheap in shift-adds, but weaker per
  round than a dense 41-bit odd constant; (v) primality is not required modulo
  $2^64$, and a low-bit-matched prime/composite comparison finds no
  primality effect; (vi) the offset basis only needs to be non-zero, and its
  particular value is statistically ordinary; (vii) the least significant
  output bit is an exact XOR of input-byte parities, the final input byte is
  the main diffusion bottleneck, and bucket reduction choice can turn the same
  FNV-1a output into underdispersed, overdispersed, or collapsed bucket
  statistics. All figures are vector SVG; all numerical results are stored as
  JSON.
]

#block(fill: rgb("#080808"), width: 100%, inset: (x: 10pt, y: 7pt), radius: 2pt)[
  *Keywords:* FNV-1a; hash function; avalanche; algebraic degree; Walsh
  transform; birthday paradox; chi-square goodness of fit; Boolean functions;
  modular arithmetic; reproducibility.
]

#pagebreak()

= Introduction

FNV-1a ("Fowler–Noll–Vo variant 1a") is minimal enough to memorise yet subtle
enough that its constants are frequently mistaken for mathematically tuned
magic. Its state is a single 64-bit word; each input byte is XORed into the
state and the result is multiplied by a fixed odd constant modulo
$2^64$. This report asks three concrete questions:

+ *Why these operations?* What statistically distinguishes XOR and
  multiplication, and why is the order "XOR then multiply" rather than the
  reverse?
+ *Why these constants?* Which properties of the multiplier and offset basis
  are enforced by algebra, and which are conventions or cost–diffusion
  trade-offs?
+ *What are the statistical consequences?* Where does FNV-1a deviate from a
  random oracle, and how does bucket extraction interact with those deviations?

The answers are established by ten experiments grouped into three families:
*A1–A3* (operation ablation, Boolean-domain analysis, diffusion geometry),
*B1–B4* (multiplier algebra, multiplier shape, primality control, offset basis),
and *C1–C3* (low-bit structure, bucket reduction/birthday bound, length
saturation). Every numerical claim in this report is computed by the scripts in
`src/` from the same Python model; no results are transcribed from intuition or
hand-tuned.

#callout[
  *Reproducibility.* The Python model is checked against five known-answer
  vectors before any experiment runs. In particular,
  $op("FNV-1a")("abc") = op("0xe71fa2190541574b")$, matching the test suite in the
  parent C playground. Fixed random seeds are used everywhere; all figure SVGs
  and JSON summaries are deterministic outputs of `uv run python -m viz.report`.
]

= Algebraic and Statistical Preliminaries

== The FNV family

#defn[FNV-1a over 64-bit words][
  Let $R_n = ZZ \/ 2^n ZZ$ and let $m = (b_1, ..., b_L) in {0, ..., 255}^L$ be
  a byte string. For a seed $c in R_64$ and multiplier $p in R_64$, define
  $h_0 = c$ and, for $i = 1, ..., L$,
  $
    h_i = p dot (h_(i-1) xor b_i) mod 2^64,
  $
  where $xor$ denotes bitwise eXclusive-OR on 64-bit words and $b_i$ is
  embedded as an unsigned 64-bit word. The hash is $H_(c,p)(m) = h_L$.
  FNV-1a uses
  $ c = op("0xcbf29ce484222325") = op("14,695,981,039,346,656,037") $
  and
  $ p = op("0x100000001b3") = 2^40 + 2^8 + 179 = op("1,099,511,628,211"). $
]

#defn[Bit indexing][
  For a word $x in {0,1}^64$, let $x_j = floor(x / 2^j) mod 2$ denote bit $j$
  (LSB-first). For a message of $L$ bytes, input bit $k = 8a + r$ means bit
  $r in {0, ..., 7}$ of byte $a in {0, ..., L-1}$. Let $e_k$ be the word with
  only bit $k$ set; then $m xor e_k$ is the message with input bit $k$
  flipped.
]

#defn[Ablation recurrence family][
  With common initial state $h_0 = c$, the compared recurrences are:
  $
    h_i^("xor") &= h_(i-1) xor b_i, \
    h_i^("add") &= (h_(i-1) + b_i) mod 2^64, \
    h_i^("madd") &= (p h_(i-1) + b_i) mod 2^64, \
    h_i^("fnv1") &= (p h_(i-1)) xor b_i, \
    h_i^("fnv1a") &= p (h_(i-1) xor b_i) mod 2^64, \
    h_i^("fnv1a-p33") &= 33 (h_(i-1) xor b_i) mod 2^64.
  $
]

The ring $R_64$ is a finite local ring with non-invertible elements exactly
those divisible by 2. Addition and multiplication wrap around; XOR is
identified with addition in the vector space $FF_2^64 = (ZZ \/ 2 ZZ)^64$.
These two algebraic structures interact only through carries: this is the
source of both FNV-1a's diffusion and its structural weaknesses.

== Sampling estimators

#defn[Avalanche matrix estimator][
  Fix input length $L$ bytes, hence $N = 8L$ input bits. Let $M$ be uniform
  over ${0,1}^{8L}$ (represented as $L$ uniform bytes). For output bit $j$ and
  input bit $k in {0, ..., N-1}$, define the conditional flip probability
  $
    A_(j,k) = op("Pr")_M [ (H(M xor e_k) xor H(M))_j = 1 ].
  $
  The $64 times N$ matrix $A = (A_(j,k))$ is the *avalanche matrix*. The
  ideal-random-function reference is $A_(j,k) = 1\/2$ for all $j,k$, since a
  random oracle flips every output bit independently with probability $1\/2$
  whenever its input changes. Its overall mean is
  $ overline(A) = 1/(64 N) sum_(j,k) A_(j,k). $
  The estimator used here with sample size $S$ is
  $
    hat(A)_(j,k) = 1/S sum_(s=1)^S bold(1)[(H(M_s xor e_k) xor H(M_s))_j = 1],
  $
  where $M_s$ are generated by a fixed deterministic PRNG. Each cell is a
  binomial proportion with standard error at most $1/(2 sqrt(S))$.
]

#defn[Order-sensitivity statistic][
  For independent uniform bytes $a, b in {0, ..., 255}$, condition on $a != b$
  and define
  $
    theta = op("Pr")[ H(a,b) = H(b,a) | a != b ].
  $
  With $T$ valid distinct-byte trials, the empirical estimator is
  $hat(theta) = N_(op("hits")) \/ T$; for $theta approx 1\/2$, its standard error
  is at most $0.5\/sqrt(T)$.
]

#defn[Boolean function measures over $FF_2$][
  Fix an input length of $L$ bytes, $n = 8L$ input bits. For each output bit
  $j$, define the Boolean function $f_j : FF_2^n -> FF_2$ by
  $f_j(x) = H(x)_j$, where $x$ encodes the message bits.
  Its algebraic normal form (ANF) is the unique multilinear polynomial over
  $FF_2$:
  $
    f_j(x) = sum_(S subset.eq [n]) a_(j,S) product_(i in S) x_i, quad a_(j,S) in FF_2.
  $
  The *algebraic degree* is $deg(f_j) = max{|S| : a_(j,S) = 1}$, with
  $deg = 0$ for a constant function. The *Walsh-Hadamard transform* at
  $a in FF_2^n$ is
  $
    hat(f)_j(a) = sum_(x in FF_2^n) (-1)^(f_j(x) + a dot x),
  $
  and the *linearity score* is
  $
    lambda(f_j) = 2^(-n) max_(a in FF_2^n) |hat(f)_j(a)|.
  $
  Thus $lambda(f) = 1$ exactly for affine functions $f(x) = a dot x + b$,
  while a random Boolean function has $lambda(f) = O(sqrt(n) 2^(-n\/2))$.
  Equivalently, the Hamming distance to the nearest affine function
  (nonlinearity) is $N(f) = 2^(n-1)(1 - lambda(f))$.
]

The ANF coefficients are computed exactly by the Möbius transform on the truth
table; Walsh coefficients are computed by the fast Walsh–Hadamard transform
(FWHT) in $O(n 2^n)$ arithmetic operations. For $L=1$ ($n=8$) and $L=2$
($n=16$) the entire truth table is feasible: $256$ and $65,536$ evaluations per
variant, respectively.

== Multiplicative algebra modulo $2^64$

#prop[Bijectivity and kernel of multiplication][
  For $n >= 1$ and $p in ZZ$, the map $T_p : R_n -> R_n$, $T_p(x) = p x mod 2^n$,
  has kernel size $gcd(p, 2^n) = 2^(min(v_2(p), n))$. Consequently:
  + $T_p$ is a bijection (an automorphism of the additive group $R_n$)
    if and only if $p$ is odd;
  + if $p$ is even with $t = v_2(p) >= 1$, every reachable output has exactly
    $2^t$ preimages, the image has size $2^(n-t)$, and
    $x, x + 2^(n-t)$ collide.
]
#callout[
  *Proof.* $p x equiv 0 (mod 2^n) <==> 2^n divides p x$. If
  $p = 2^t q$ with $q$ odd, this is $2^(n-t) divides x$, which has exactly
  $2^t$ residues modulo $2^n$. Every linear map between finite groups has
  kernel of size equal to the number of preimages of every image point, so
  injectivity $<==>$ kernel trivial $<==>$ $t = 0$ $<==>$ $p$ odd. For odd
  $p$, Bézout's identity gives $u p + v 2^n = 1$, so $u = p^(-1) mod 2^n$.
]

For FNV-1a's prime, $gcd(p,2^64)=1$, and the inverse modulo $2^64$ is
$
  p^(-1) = op("14,886,173,955,864,302,971"), quad p dot p^(-1) mod 2^64 = 1.
$
This invertibility is a hard algebraic constraint; primality is unrelated to it
because every odd integer is invertible modulo $2^64$.

#prop[Low-bit projection depends only on the multiplier residue][
  For every $k in {1, ..., 8}$, every seed $c$, every message $m$, and every
  pair of multipliers $p, q$ with $p equiv q (mod 2^k)$,
  $
    H_(c,p)(m) mod 2^k = H_(c,q)(m) mod 2^k.
  $
  In particular, $p equiv q (mod 2^12)$ implies identical values modulo
  $2^10$ for all messages, and therefore identical bucket histograms for every
  $m = 2^10$ low-bit table.
]
#callout[
  *Proof.* On residues modulo $2^k$ with $k <= 8$, a byte $b_i < 2^8$ affects
  only bits below $k$; hence $(h xor b_i) mod 2^k = (h mod 2^k) xor b_i$.
  Multiplication modulo $2^k$ depends only on the two residue classes. By
  induction on $i$, $h_i mod 2^k$ is computed by the same recurrence using
  only $c mod 2^k$, $p mod 2^k$, and the byte sequence. Equality for $k=10$
  follows from equality for $k=12$, and buckets given by the low 10 bits are
  identical for all keys.
]

#prop[Least-significant-bit parity law][
  Let $c = h_0$. For every message $m = (b_1, ..., b_L)$,
  $
    H_(c,p)(m)_0 = c_0 xor (b_1)_0 xor dots.c xor (b_L)_0,
  $
  where $c_0$ and $(b_i)_0$ denote the LSBs and $xor$ is XOR. In
  particular, output bit 0 depends on the message only through the parity of
  the input-byte LSBs.
]
#callout[
  *Proof.* Reduction modulo 2 is a ring homomorphism from $ZZ$ to $FF_2$.
  Since $p$ is odd, $p equiv 1 (mod 2)$. Therefore the recurrence becomes
  $h_i mod 2 = (h_(i-1) mod 2) xor (b_i mod 2)$ in $FF_2$; iterating gives the
  stated parity formula. Every higher output bit, however, receives carry
  contributions from lower bits.
]

== Collision and bucket statistics

#defn[Birthday collision probability in $m$ buckets][
  If $n$ keys are hashed independently and uniformly into $m$ buckets, the
  exact probability of at least one collision is
  $
    P_(op("coll"))(n, m) = 1 - product_(i=0)^(n-1) (1 - i/m)
      = 1 - exp(-(n(n-1))/(2m) + O(n^3/m^2)).
  $
  For $n = 64$ and $m = 1024$, the exact value is
  $P_(op("coll"))(64,1024) = 0.86611257...$. This formula is the null model
  against which bucket-collision measurements are compared.
]

#defn[Chi-square uniformity statistic][
  Let $O_1, ..., O_m$ be bucket counts after placing $N$ keys into $m$ buckets,
  and let $E = N\/m$. The Pearson statistic is
  $
    chi^2 = sum_(i=1)^m ((O_i - E)^2)/E, quad "df" = m - 1, quad R = chi^2 \/ "df".
  $
  For independent uniform hashing, $chi^2 approx chi^2_m-1$ asymptotically,
  so $E[R] approx 1$. Systematic values $R << 1$ indicate *underdispersion*
  (bucket counts too regular—deterministic structure), while $R >> 1$
  indicates *overdispersion* or bucket collapse. For deterministic key sets,
  this is used as a calibrated uniformity benchmark rather than a formal
  sampling p-value.
]

#defn[Finalizer used as a repair control][
  The splitmix64 finalizer $F : R_64 -> R_64$ is
  $
    z_1 &= (x + op("0x9e3779b97f4a7c15")) mod 2^64, \
    z_2 &= ((z_1 xor (z_1 >> 30)) dot op("0xbf58476d1ce4e5b9")) mod 2^64, \
    z_3 &= ((z_2 xor (z_2 >> 27)) dot op("0x94d049bb133111eb")) mod 2^64, \
    F(x) &= z_3 xor (z_3 >> 31),
  $
  where $>>$ is logical right shift. The *finalized FNV-1a* variant is
  $F(H(m))$, used in A3, C2, and C3 to test whether defects are intrinsic to
  the state size or are caused by the weak per-byte diffusion.
]

= Experimental Protocol

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  table.header([*Experiment*], [*What is measured*], [*Sample / domain*], [*Nature*]),
  [A1], [operation ablation, avalanche matrix, order sensitivity], [$S=64$, $L=8$, $T=4000$], [Monte Carlo],
  [A2], [ANF degree, Walsh linearity score], [exhaustive $2^8$, $2^16$ inputs], [exact Boolean],
  [A3], [diffusion by byte, popcount of differences], [$S=2000$, $L=8$ + matrices], [Monte Carlo],
  [B1], [kernel size, inverse, bit bias], [exact algebra + $S=12000$], [exact + Monte Carlo],
  [B2], [avalanche vs length for multiplier families], [lengths $1...32$, $S=48$], [Monte Carlo],
  [B3], [prime vs low-bit-matched composite, 24 pairs], [$S_(op("aval")) = 64$, 4096 keys], [paired test],
  [B4], [seed zero vs non-zero seed ensemble], [$34$ seeds, 4096 keys], [Monte Carlo],
  [C1], [LSB parity law and output-bit bias], [all $2^16$ 2-byte inputs + $S=160$], [exact + Monte Carlo],
  [C2], [buckets, chi-square, birthday curves], [$N=10^4$, $m=1024/1009$], [deterministic + Monte Carlo],
  [C3], [avalanche vs message length], [$L=1...64$, $S=32$], [Monte Carlo],
)

All random sectors use `random.Random` with fixed seeds (e.g. A1 matrix seed
$20261216$, order-sensitivity seed 3, B3 seed 7 / paired seed 20261216). The
Python model is bit-exact with respect to the unsigned 64-bit recurrence; the
known-answer vectors are $(b"", b"a", b"ab", b"abc", b"hello")$. Source data for
every table and figure are saved under `results/fnv1a/*.json`; the SVG figures
under `figures/fnv1a/` are rendered directly from those numbers with a black
canvas, serif text, and Computer Modern mathtext.

#note[Reading the heatmaps][
  In every avalanche heatmap, the horizontal axis is the flipped input bit
  $k$ (grouped by byte), the vertical axis is the output bit $j$, and colour is
  $hat(A)_(j,k)$. Rows are output bits, columns are input bits; $hat(A) = 1$
  means that output bit always flips over the sampled messages, while
  $hat(A) = 0$ means it never flips.
]

= Results and Analysis

== A1. Operation ablation: what XOR and multiplication each contribute

A common explanatory error is to say "XOR scrambles bits." In fact XOR never
moves a bit from one position to another. In the FNV family the two operations
have distinct algebraic and statistical roles, and A1 isolates them.

#fig("../figures/fnv1a/A1_ablation_heatmaps.svg", [A1 avalanche matrices for six recurrence variants on 8-byte random inputs ($S=64$). Each panel has shape $64 times 64$; the title shows the overall mean $overline(A)$.])

#fig("../figures/fnv1a/A1_operation_summary.svg", [A1 summary: overall avalanche $overline(A)$ (left) and empirical 2-byte order-collision rate $hat(theta)$ for $a != b$ (right).])

#let a1rows = (
  ("XOR-only", "0.016", "1.000", "h <- h xor b"),
  ("ADD-only", "0.031", "1.000", "h <- h + b"),
  ("MUL-ADD", "0.362", "0.000", "h <- h*p + b"),
  ("FNV-1", "0.343", "0.000", "h <- (h*p) xor b"),
  ("FNV-1a", "0.399", "0.000", "h <- (h xor b)*p"),
  ("FNV-1a (p=33)", "0.184", "0.000", "h <- (h xor b)*33"),
)
#table(
  columns: (auto, auto, auto, auto),
  align: (left, right, right, left),
  table.header([*Variant*], [*$overline(A)$*], [*$hat(theta)$*], [*Recurrence*]),
  ..a1rows.map(r => (r.at(0), r.at(1), r.at(2), raw(r.at(3)))).flatten(),
)

*Mechanism.* For XOR-only, $h_i^("xor") = c xor b_1 xor dots.c xor b_L$.
Every output bit $h_j$ depends only on the same-position input bits, and the
map is entirely affine over $FF_2$; its avalanche matrix has exactly 64 non-zero
entries all equal to 1 (eight output bits times eight input-byte copies),
giving $overline(A) = 64\/4096 = 1/64 approx 0.0156$. Add-only has carries
inside the state but remains commutative and never moves low bits upward on
average; its matrix shows only local triangular carry fringes and
$overline(A) approx 0.031$. XOR-only and Add-only satisfy
$H(a,b) = H(b,a)$ identically (both operations are associative and
commutative with the same seed structure), hence $hat(theta) = 1.000$ in all
4000 distinct-byte trials. In contrast, every variant that interleaves
multiplication has `order_collision_rate` 0/3984 in the sample: multiplication
is non-commutative with byte insertion and breaks order symmetry.

Multiplying each step by $p$ introduces carries and spreads the input-bit
influence upward. FNV-1 and FNV-1a have similar *overall* means ($0.343$ vs
$0.399$) but, as shown in A3, very different spatial distributions: the scalar
$overline(A)$ averages over output locations and hides the final-byte
bottleneck. Replacing the FNV prime by small $p=33$ lowers the overall mean to
$0.184$: multiplication alone does not guarantee diffusion; the multiplier's
bit structure matters.

== A2. GF(2) linearity and algebraic degree

#fig("../figures/fnv1a/A2_linearity.svg", [A2 linearity score $lambda(f_j)$ for each output bit $j$, on the complete 1-byte and 2-byte input domains; shaded band is the 10th–90th percentile of random Boolean functions. Log scale.])

#fig("../figures/fnv1a/A2_algebraic_degree.svg", [A2 algebraic degree $deg(f_j)$ per output bit over $FF_2$ on the complete 1-byte and 2-byte domains.])

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([*Variant*], [*1B mean $lambda$*], [*1B mean deg*], [*2B mean $lambda$*], [*2B mean deg*]),
  [XOR-only], [1.000], [0.125], [1.000], [0.125],
  [ADD-only], [0.955], [0.828], [0.917], [1.328],
  [MUL-ADD], [0.961], [0.953], [0.821], [3.438],
  [FNV-1], [1.000], [0.125], [0.837], [2.312],
  [FNV-1a], [0.846], [2.000], [0.574], [8.562],
  [FNV-1a (p=33)], [0.953], [0.734], [0.880], [2.656],
)

Random Boolean reference (24 simulated truth tables per domain): for $n=8$
variables median $lambda = 0.180$ (q10–q90 $0.159$–$0.216$); for $n=16$
variables median $lambda = 0.0175$ (q10–q90 $0.0165$–$0.0192$).

Three observations stand out. First, XOR-only has $lambda = 1$ for every output
bit and algebraic degree 1 for the active bits; zero/constant output bits have
degree 0, giving mean degree $8\/64 = 0.125$. Second, for one input byte,
FNV-1 also has $lambda = 1.000$ and mean degree $0.125$: multiplying before the
final XOR only makes high bits a constant function of the seed and leaves the
low 8 bits an affine XOR of the input byte. The last XOR is not multiplied
again, so nonlinearity never reaches the output. Reversing the order in
FNV-1a—XOR then multiply—forces the byte through a multiply whose carries
create nonlinearity: one-byte FNV-1a has mean degree 2.00, and two-byte FNV-1a
has mean degree 8.56 with output-bit degrees up to 16. Third, despite this
growth, FNV-1a over two bytes still has mean $lambda = 0.574$, whereas a
random 16-variable Boolean function gives $0.0175$. Thus two bytes are far
from a random oracle: low output bits retain strong correlation structure, and
FNV-1a's "random-looking" behavior on practical keys relies on accumulating
many rounds (more input bytes), not on any single round.

== A3. Diffusion geometry, final-byte weakness, and order

#fig("../figures/fnv1a/A3_last_byte_weakness.svg", [Left: mean avalanche by input-byte position for FNV-1, FNV-1a, and finalized FNV-1a ($L=8$). Right: histogram of changed output-bit counts for single-bit flips in byte 0 vs final byte 7 (FNV-1a; 2000 trials per distribution).])

#fig("../figures/fnv1a/A3_multiply_diffusion.svg", [Left: number of shifted prime bits affected by one multiply, $op("popcount")((p dot 2^k) mod 2^64)$ for $k=0, ..., 63$; the prime has weight 7 (`0b100000000000000000000000000000000000000110110011`). Right: FNV-1 vs FNV-1a avalanche for byte 0 vs final byte.])

Consider a message ending in byte $b_L$. Before the last round the state
$s = h_(L-1)$ does not depend on $b_L$. FNV-1a outputs
$p(s xor b_L) mod 2^64$. Flipping bit $r <= 7$ of $b_L$ changes $s xor b_L$ by a
single bit, so the arithmetic output difference is
$plus.minus p dot 2^r mod 2^64$. Since $p$ has only 7 set bits, only seven
shifted bit positions are directly introduced by this multiply; the observed
XOR difference additionally inherits carry/borrow propagation and has mean
popcount 9.25—still far below the ideal 32. The histogram confirms all final-byte
flips lie mostly between 5 and 15 changed bits, whereas byte-0 flips average
30.74. A flip in the first byte passes through eight rounds, giving carries
time to densify. In FNV-1, byte $L$ is XORed only after the last multiply, so
flipping a final-byte bit changes exactly one output bit: its mean avalanche is
$0.02$ versus $0.15$ for FNV-1a. Appending a strong finalizer $F$ removes this
bottleneck in one shot: overall avalanche rises from $0.399$ to $0.501$
(low-byte mean from $0.349$ to nearly $0.5$).

== B1. Why the multiplier must be odd

#fig("../figures/fnv1a/B1_odd_multiplier.svg", [Left: kernel size $gcd(p,2^64)$ for four multipliers on a log scale. Right: output-bit bias $|op("Pr")\["bit"_j = 1\] - 1\/2|$ on 12,000 random 8-byte keys for odd FNV $p$ vs even $p-1$.])

By Proposition 1, the map $x -> p x mod 2^64$ is a bijection exactly when $p$
is odd. For FNV's odd *p*, $gcd(p, 2^64)=1$, the inverse exists and verifies
$p dot p^(-1) mod 2^64 = 1$; kernel size is 1 and no information is lost in the
multiplication step. For $p_(op("even")) = p - 1 = 2^40+2^8+178$ (even, $v_2=1$), the
kernel is ${0, 2^63}$, image size is $2^63$, and every reachable output has two
preimages; $0$ and $2^63$ map to the same value (both 0). Empirically, its
output bit 0 is identically zero; the measured bias is $0.500$, while the odd
multiplier's maximum bias over all 64 output bits on 12,000 random keys is
$0.010$ (sampling noise). For $p dot 2^4$, kernel size is $16$ and image size
is $2^60$; for $2^40$, kernel size is $2^40$ and the image fraction is
$2^(-40)$. This is a structural requirement, independent of any statistical
tuning.

== B2. Multiplier size and binary shape: sparse vs dense odd constants

#fig("../figures/fnv1a/B2_multiplier_avalanche_by_length.svg", [Mean avalanche vs message length for selected odd multipliers and random odd 41/64-bit ensembles (shaded band: 10th–90th percentile across 12 random draws).])

#fig("../figures/fnv1a/B2_multiplier_cost_vs_diffusion.svg", [Left: shift-add cost proxy $op("popcount")(p)$. Right: mean 2-byte avalanche vs $op("popcount")(p)$ for the same multipliers; random odd ensembles are shown as scattered points.])

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([*Multiplier $p$*], [*$op("popcount")(p)$*], [*bit length*], [*2-byte $overline(A)$*], [*8-byte $overline(A)$*]),
  [33], [2], [6], [0.064], [0.186],
  [65599], [7], [17], [0.129], [0.352],
  [$2^32+1$], [2], [33], [0.041], [0.042],
  [$2^40+1$], [2], [41], [0.038], [0.043],
  [$2^40 + op("0xb3")$], [6], [41], [0.184], [0.386],
  [FNV $p$], [7], [41], [0.206], [0.401],
  [random odd 41-bit (mean of 12)], [21.6], [41], [0.414], [0.460],
  [random odd 64-bit (mean of 12)], [30.6], [64], [0.470], [0.471],
)

*Correction to the folklore.* The FNV prime is
$p = 2^40 + 2^8 + 179 = op("0x100000001b3")$; its binary weight is
$op("popcount")(p) = 7$, not 12, while a random 41-bit odd constant with bit 40
set has expected weight $1 + 1 + 19.5 = 21.5$ (observed mean $21.6$ for our 12
draws). The FNV prime is therefore a *sparse* multiplier, not a typical random
41-bit odd number. Multiplication cost by shift-add is proportional to set
bits (at most $op("popcount")(p) - 1$ additions plus shifts), so sparse $p$ is
cheap; however, per-round diffusion is weaker: random dense 41-bit odd
multipliers already achieve $0.414$ mean avalanche on 2-byte messages vs
$0.206$ for the FNV prime, and $0.460$ vs $0.401$ on 8-byte messages. Extreme
sparse constants such as $2^40+1$ or $2^32+1$ have only $0.04$ avalanche—their
single set bit plus one low bit barely spreads. FNV-1a compensates for sparse
$p$ by applying one XOR-multiply round per byte; short messages therefore
remain the weak regime, and a finalizer closes the gap immediately. The
takeaway is a cost–diffusion trade-off—odd, sufficiently wide, and sufficiently
populated versus sparse for cheap implementation—not "prime is optimal."

== B3. Is primality needed? A low-bit-matched control

A naive comparison of random primes and composites is confounded. Sparse
weight-7 41-bit constants frequently have trivial low-bit residues (for example
$p mod 1024 = 1$), and by Proposition 2 that residue alone determines the low
10-bit bucket distribution. We therefore pair each weight-7 41-bit prime $p$
with an odd composite $q$ having the *same bit length 41, same weight 7, and
the same low 12 bits* ($p equiv q mod 2^12$). Each group contains 24 multipliers.

#fig("../figures/fnv1a/B3_prime_vs_composite.svg", [B3 paired comparison: each point is one matched prime/composite pair; the dashed diagonal is $y = x$. Left: mean avalanche at $L=4$ ($S=64$). Right: $chi^2\/"df"$ for 4096 random 8-byte keys into $m=1024$ low-bit buckets (log–log). Overlapping markers are exact ties.])

Results: mean 4-byte avalanche is $0.342$ for primes and $0.336$ for matched
composites; a two-sided paired Wilcoxon signed-rank test gives $p = 0.188$
($n=24$ pairs), no evidence of a primality effect. The right panel is stronger
still: for every pair, the low-bit $chi^2$ values are *exactly identical*
(paired difference identically 0), because both members share the same residue
modulo $2^10$ and Proposition 2 forces identical low-bit bucket counts for
every message. Both groups show the same wide spread of $chi^2\/"df"$
(caused by varying low-bit sparsity across pairs), with equal values pairwise.
Modulo $2^64$, oddness is necessary and sufficient for a bijective
multiplication; primality is only a specification/historical label. A caveat:
with $n=24$ pairs the avalanche test has limited power to detect tiny effects,
but there is no sign of an effect and low-bit algebra proves exact equivalence
there.

== B4. Offset basis: non-zero versus an arbitrary seed

#fig("../figures/fnv1a/B4_offset_basis.svg", [Left: probability that prefixing an 8-byte message with a zero byte leaves the FNV-1a hash unchanged. Right: non-zero seed ensemble (random odd/even and small/structured seeds) with mean 4-byte avalanche vs random-key bucket $chi^2\/"df"$; FNV offset basis and zero seed are marked.])

If $c = 0$, then $h_0 = 0$ and a byte $b_i = 0$ satisfies
$0 xor 0 = 0$ and $p dot 0 = 0$: zero is a fixed point. Consequently
$H_0(b"") = 0$, $H_0(b"\\x00"^16) = 0$, and for every message $m$,
$H_0(b"\\x00" plus m) = H_0(m)$—leading zero bytes vanish completely. The
prefix-collision test shows probability $1.000$ for seed 0 versus $0.000$ for
seed 1 and FNV's offset basis (and $0.000$ across random non-zero seeds). So
"non-zero" is the structural constraint. Is the specific value special? Across
34 non-zero seeds (random odd, random even, small/structured), mean 4-byte
avalanche has median $0.318$ and q10–q90 interval $[0.316, 0.319]$; the FNV
offset basis gives $0.3174$, sitting in the middle of the cloud. A zero seed
also sits in the same average-averaged-avalanche cloud—its defect is exposed
by the prefix/fixed-point test, not by random-message statistics. The exact
FNV constant is a published convention (like an arbitrary primitive root),
not a statistically optimised value.

== C1. Exact low-bit structure

#fig("../figures/fnv1a/C1_low_bit_structure.svg", [Left: $op("Pr")$(output bit $j$ flips) when flipping one uniformly random input bit among 64, for 8-byte messages ($S=160$); bits 0–7 highlighted. Right: exact parity law behavior—flipping a byte LSB toggles output bit 0 with probability 1, flipping any other input bit with probability 0.])

By Proposition 3, the output LSB obeys exactly
$H_(c,p)(m)_0 = c_0 xor (b_1)_0 xor dots.c xor (b_L)_0$. With the FNV offset basis
$c_0 = 1$. Exhaustive evaluation over all $2^16$ two-byte messages verifies the
law with fraction $1.000$ (65,536/65,536). Among the 64 input bits, exactly 8
are byte LSBs; flipping one of those toggles output bit 0 with probability
$1.000$, while flipping any of the other 56 bits leaves it unchanged with
probability $0.000$. Therefore if one input bit is chosen uniformly at random
and flipped, the probability that output bit 0 flips is exactly
$8\/64 = 0.125$, matching the measured first bar. The observed mean avalanche
for the low output byte is $0.349$, compared with about $0.4$–$0.5$ at high
output bits. This is a precise finite-field statement, not a Monte Carlo
artefact; its practical consequence is that low-bit bucket reductions can
exhibit strong algebraic regularity.

== C2. Bucket reduction, uniformity, and the birthday bound

#fig("../figures/fnv1a/C2_bucket_strategies.svg", [C2: $chi^2\/"df"$ (left, log colour scale) and maximum bucket load divided by expected load $lambda = N\/m$ (right) for three key families and four reduction strategies ($N=10,000$ keys).])

#fig("../figures/fnv1a/C2_birthday_collision.svg", [C2: empirical probability of at least one collision among $n$ keys in $m=1024$ buckets vs exact birthday curve $1 - product_i (1 - i/m)$ (400 trials; shuffles use fresh trial-identifying prefixes/keys).])

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, left, right, right, right),
  table.header([*Key family*], [*Reduction*], [*$chi^2\/"df"$*], [*max load*], [*empty buckets*]),
  [sequential `key0...key9999`], [low 10], [0.384], [16], [0],
  [sequential], [high 10], [79.440], [180], [875],
  [sequential], [prime 1009], [0.803], [19], [0],
  [sequential], [finalizer + low 10], [1.019], [21], [0],
  [random 8-byte], [low 10], [1.051], [24], [0],
  [random 8-byte], [high 10], [0.996], [20], [0],
  [random 8-byte], [prime 1009], [1.035], [20], [0],
  [random 8-byte], [finalizer + low 10], [0.952], [22], [0],
  [random 64-byte], [low 10], [0.994], [24], [0],
  [random 64-byte], [high 10], [0.972], [20], [0],
  [random 64-byte], [prime 1009], [0.996], [23], [0],
  [random 64-byte], [finalizer + low 10], [1.018], [20], [0],
)

For random keys, every reduction strategy sits near the uniform reference
$chi^2\/"df" approx 1$ and matches the birthday curve: at $n=64$ empirical
collision probability is $0.868$ versus exact $0.866$. For deterministic
sequential keys, however, the same FNV-1a output gives wildly different
behavior depending on how buckets are selected:

- *Low 10 bits are too regular.* $chi^2\/"df" = 0.384$ (far below expectation
  1), maximum load only 16 vs expected $lambda = 9.77$, and measured collision
  probability at $n=64$ is $0.113$ vs the random-bucket birthday probability
  $0.866$. Underdispersion here reflects deterministic algebra, not safety: the
  function is not behaving like an independent random hash; it is simply
  correlating in a favourable-looking direction for this sequential key family.
- *High 10 bits collapse* for short keys sharing a prefix: $chi^2\/"df" =
  79.44$, 875 of 1024 buckets empty, maximum load 180 (vs expected 9.77). The
  reason is structural: with only a few input bytes, high output bits of
  $h_L = p (h_(L-1) xor b_L)$ depend mainly on low state bits influenced by the
  last one or two bytes; shared prefixes occupy comparatively few high-bit
  patterns. Using the high bits is not a universal fix.
- *Prime modulus $m=1009$* reduces but does not eliminate the distortion
  ($chi^2\/"df" = 0.803$ for sequential keys); it mixes all bits via modulo
  reduction rather than truncation, yielding noticeably more random-like
  behaviour than low/high slicing, yet still not identical to a random
  function.
- *Adding the splitmix64 finalizer before low-bit selection* restores near-ideal
  bucket behavior for sequential keys ($chi^2\/"df" = 1.019$, max load 21) and
  restores the empirical birthday curve ($0.855$ at $n=64$). The finalizer
  supplies the full-width avalanche that FNV's sparse multiply does not.

The birthday formula $P_(op("coll"))(64,1024)=0.866$ is exact; all measured
random-key and finalized values ($0.868$, $0.855$) agree within Monte Carlo
error ($sqrt(p(1-p)/400) approx 0.017$). The sequential-low result $0.113$ is
far outside that error band, illustrating that chi-square and collision
statistics can detect structural non-randomness long before exhaustive
collision search could.

== C3. Avalanche saturation with key length

#fig("../figures/fnv1a/C3_avalanche_vs_length.svg", [C3: mean avalanche (left) and final-byte avalanche (right) vs message length $L=1...64$ for FNV-1, FNV-1a, and FNV-1a + splitmix64 finalizer ($S=32$ per length). Dashed red line: ideal $1\/2$.])

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([*Variant*], [*$L=1$*], [*$L=4$*], [*$L=8$*], [*$L=64$*]),
  [FNV-1], [0.016], [0.211], [0.341], [0.463],
  [FNV-1a], [0.143], [0.318], [0.399], [0.470],
  [FNV-1a + finalizer], [0.497], [0.498], [0.499], [0.500],
)

FNV-1a approaches but never reaches $0.5$ as length grows: each added byte adds
one sparse multiply round, slowly filling the avalanche matrix. The final-byte
curve shows the same story from the other side: the last byte always has only
one multiply, so its avalanche saturates around $0.15$; earlier bytes improve
with position. The splitmix64 finalizer brings every length from $L=1$ onward to
$approx 0.50$, confirming that the bottleneck is not message entropy but
insufficient carry rounds per byte. For short keys, this explains the empirical
rule of thumb that FNV-1a is excellent for cheap, benign short identifiers and
weak when strong diffusion or adversarial robustness is required.

= Synthesis and Limitations

#callout[
  *Design constraints distilled.*
  + *XOR* contributes GF(2)-linear input combination, zero cost, and parity
    cancellation; it is indispensable for mixing input bits without carries,
    but by itself yields only affine functions, no bit-position movement, and
    order insensitivity.
  + *Multiplication* by an odd constant is the nonlinear carry engine and the
    upward triangular map modulo $2^64$. Oddness is a hard bijectivity
    requirement; bit width sets the range of per-round diffusion; Hamming
    weight sets the cost–diffusion trade-off.
  + *Order* matters: XOR must precede the final multiply so the last input
    byte participates in a multiply; otherwise final-byte avalanche collapses.
  + *Primality* is not required for bijectivity modulo $2^64$; paired controls
    show no primality effect once low-bit structure is matched.
  + *Offset basis* must be non-zero to avoid the zero fixed point and
    leading-zero invariance; its particular value is a convention.
  + *Bucket extraction is part of the hash design:* low bits can be
    algebraically regular (parity leak, underdispersion), high bits can
    collapse on short shared-prefix keys, prime modulus partially mitigates,
    and a finalizer removes the structural bias.
]

*Limitations.* (1) A1, A3, B1–B2, B4, C1–C2 use finite Monte Carlo samples;
their conclusions are based on effect sizes far exceeding sampling error, but
the numbers are estimates, not exact population values. (2) A2 is exhaustive
only up to two input bytes ($n=16$); larger domains are infeasible and two-byte
results already show saturation trends, not a full asymptotic proof. (3) C2's
$chi^2$ values for deterministic sequential keys are benchmark comparisons
rather than formal p-values; the birthday curve uses fresh trials with
analysis-specific distinct keys. (4) B3's 24 matched pairs provide no evidence
of a primality effect ($p=0.188$), but low statistical power cannot rule out
tiny differences in avalanche; modulo $2^64$ algebra and exact low-bit identity
do rule out primality dependence for the theoretical mechanisms examined.
(5) Results are specific to 64-bit FNV-1a with the standard seed and prime;
other bit widths or hardware platforms could alter finite-sample estimates,
though the algebra of odd multiplication carries over.

#note[Practical recommendation][
  Use FNV-1a only for non-adversarial, cheap, short-key hashing at moderate
  security requirements. Prefer prime-modulus or finalizer-augmented bucket
  reduction over raw low-bit or high-bit truncation; if adversarial inputs,
  collision resistance, or near-random non-cryptographic diffusion are needed,
  adopt a stronger mixing hash (e.g. splitmix64, xxHash, MurmurHash, SipHash)
  rather than FNV-1a alone.
]

= Conclusion

A statistical lens turns FNV-1a's apparent magic constants into a small set of
explicit mechanisms. XOR-only is affine and order-insensitive; adding an odd
multiplication creates carries, upward diffusion, and order sensitivity; XOR
before the multiply is what allows the final byte to be diffused at all. The
multiplier is odd by necessity, 41 bits wide and unusually sparse (Hamming
weight 7) by design trade-off—cheaper than dense odd constants, but slower to
avalanche per round. Primality is not a requirement modulo $2^64$, and
low-bit-matched prime/composite pairs behave identically in low-bit bucket
statistics and statistically indistinguishably in avalanche. The offset basis
only needs to be non-zero; zero is a fixed point that swallows leading zero
bytes, while nonzero values, including the official constant, are statistically
ordinary. Finally, the exact parity law for output bit 0, the final-byte
bottleneck, the length-dependent avalanche saturation, and the dramatically
different bucket statistics under low-bit, high-bit, prime-modulus, and
finalized reductions together explain why FNV-1a is simple and useful—and why
it is neither a random oracle nor a cryptographic hash function.

= References

#set par(justify: false, leading: 0.45em)
#set text(size: 9.2pt)
#block[
  [1] G. Fowler, L. C. Noll, K.-P. Vo, *FNV hash functions (FNV-1 and FNV-1a),*
  technical note and reference implementation, 1991.
]

#block[
  [2] D. E. Knuth, *The Art of Computer Programming, Volume 3: Sorting and
  Searching,* 2nd ed., Addison-Wesley, 1998 (hashing, hash functions, and
  expected chain length).
]

#block[
  [3] J. L. Carter and M. N. Wegman, "Universal classes of hash functions,"
  *Journal of Computer and System Sciences,* vol. 18, no. 2, pp. 143–154, 1979.
]

#block[
  [4] T. Siegenthaler, "Correlation-immunity of nonlinear combining functions
  for cryptographic applications," *IEEE Transactions on Information Theory,*
  vol. 30, no. 5, pp. 776–780, 1984.
]

#block[
  [5] C. Carlet, *Boolean Functions for Cryptography and Coding Theory,*
  Cambridge University Press, 2021 (algebraic normal form, Walsh transform,
  nonlinearity, and algebraic degree).
]

#block[
  [6] R. L. Graham, D. E. Knuth, and O. Patashnik, *Concrete Mathematics,*
  2nd ed., Addison-Wesley, 1994 (birthday problem and asymptotic bounds).
]
