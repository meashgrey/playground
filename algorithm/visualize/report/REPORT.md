# FNV-1a 统计实验报告

所有图表为 SVG，位于 `visualize/figures/fnv1a/`；每个实验的原始指标在 `visualize/results/fnv1a/*.json`。文字使用衬线字体，公式使用 Computer Modern 数学字体。

实现先用 5 个已知答案校验：`fnv1a("abc") = 0xe71fa2190541574b`。`offset basis = 0xcbf29ce484222325`，`FNV prime = 0x100000001b3`，`bit_length(p) = 41`，`popcount(p) = 7`。

## A1. 操作消融：异或和乘法各自贡献什么

![A1 avalanche matrices](../figures/fnv1a/A1_ablation_heatmaps.svg)

![A1 summary](../figures/fnv1a/A1_operation_summary.svg)

| 变体 | 平均雪崩 $\bar A$ | 2 字节异序碰撞率 $P[H(a,b)=H(b,a)]$ |
| --- | ---: | ---: |
| xor-only | 0.016 | 1.000 |
| add-only | 0.031 | 1.000 |
| mul-add | 0.362 | 0.000 |
| FNV-1 | 0.343 | 0.000 |
| FNV-1a | 0.399 | 0.000 |
| fnv1a-p33 | 0.184 | 0.000 |

**读法**：XOR-only 的雪崩只有 `0.016`，矩阵是对角线上的固定 bit 平移，没有进位也没有 bit 位置移动；Add-only 也只有 `0.031`，而且两者都把 `H(a,b)=H(b,a)` 当作恒等式（碰撞率 1.000）。给递推加入乘法后开始出现进位雪崩，但 FNV-1（先乘后异或）与 FNV-1a（先异或后乘）仍在同一量级；小乘数 33 只有 `0.184`，说明乘数形状也决定扩散。

## A2. GF(2) 线性度与代数次数

![A2 linearity](../figures/fnv1a/A2_linearity.svg)

![A2 algebraic degree](../figures/fnv1a/A2_algebraic_degree.svg)

| 变体 | 1 字节平均 linearity | 1 字节平均次数 | 2 字节平均 linearity | 2 字节平均次数 |
| --- | ---: | ---: | ---: | ---: |
| xor-only | 1.000 | 0.12 | 1.000 | 0.12 |
| add-only | 0.955 | 0.83 | 0.917 | 1.33 |
| mul-add | 0.961 | 0.95 | 0.821 | 3.44 |
| FNV-1 | 1.000 | 0.12 | 0.837 | 2.31 |
| FNV-1a | 0.846 | 2.00 | 0.574 | 8.56 |
| fnv1a-p33 | 0.953 | 0.73 | 0.880 | 2.66 |

随机 Boolean 函数参考：8 变量 linearity 中位数 `0.180`，16 变量中位数 `0.018`。

**读法**：XOR-only 及 1 字节输入下的 FNV-1 的 linearity 都是 `1.0`、代数次数 1：输出 bit 完全是指输入的仿射函数。FNV-1a 因为“异或后再乘”，乘法进位把代数次数抬到最高 8/16，并把线性度拉低；但 2 字节输入时 FNV-1a 的平均 linearity 仍远高于随机函数（`0.57` 对 `0.0175`），说明 2 个字节还不足以让 FNV-1a 变成“随机 oracle”，低 bit 仍保留明显结构。

## A3. 扩散锥、末字节弱点与顺序

![A3 last byte weakness](../figures/fnv1a/A3_last_byte_weakness.svg)

![A3 multiply diffusion](../figures/fnv1a/A3_multiply_diffusion.svg)

- FNV prime 的 popcount 只有 `7`（不是 12），一次乘法把单个 bit 差异映射为 `p * 2^k mod 2^64`，只改变约 `popcount` 级别的输出 bit。
- FNV-1a 在 8 字节输入上：翻转首字节的 bit 平均改变 `30.74` 个输出 bit，翻转末字节只有 `9.25` 个（理想 32）。
- 整体雪崩：FNV-1 `0.343`，FNV-1a `0.399`，加 finalizer 后 `0.501`。

## B1. 奇数约束：模 2^64 下的双射性

![B1 odd multiplier](../figures/fnv1a/B1_odd_multiplier.svg)

- `gcd(p, 2^64) = 1`，存在逆元 `14886173955864302971`，且 `p * p^-1 mod 2^64 == 1`：`True`。
- `p_even = p - 1` 的 kernel 大小为 `2`，故 `x` 与 `x + 2^63` 步进同一个输出；它的输出 bit 0 永远为 0，偏差实测 `0.500`，奇数乘数仅 `0.010`。
- `2^40` 的 kernel 为 `2^40`：值域只剩 `1/2^40`。奇偶性是硬约束，不是经验偏好。

## B2. 乘数大小与二进制形状

![B2 multiplier length](../figures/fnv1a/B2_multiplier_avalanche_by_length.svg)

![B2 cost vs diffusion](../figures/fnv1a/B2_multiplier_cost_vs_diffusion.svg)

| 乘数 | popcount | bit length | 2 字节雪崩 | 8 字节雪崩 |
| --- | ---: | ---: | ---: | ---: |
| 33 | 2 | 6 | 0.064 | 0.186 |
| 65599 | 7 | 17 | 0.129 | 0.352 |
| $2^{32}+1$ | 2 | 33 | 0.041 | 0.042 |
| $2^{40}+1$ | 2 | 41 | 0.038 | 0.043 |
| $2^{40}+0xb3$ | 6 | 41 | 0.184 | 0.386 |
| FNV $p$ | 7 | 41 | 0.206 | 0.401 |
| 随机 41-bit 奇数均值 | 21.6 | 41 | 0.414 | 0.460 |
| 随机 64-bit 奇数均值 | 30.6 | 64 | 0.470 | 0.471 |

**重要修正**：FNV prime 的 popcount 是 7，远低于随机 41-bit 奇数（约 20）。因此它不是“随机 41-bit 奇数云里的普通一员”，而是**稀疏乘数**：移位加成本低，但每轮扩散弱于同宽度的稠密奇数（2 字节雪崩 0.21 对 0.41，8 字节 0.40 对 0.46）。极稀疏的 `2^40+1`、`2^32+1` 甚至只有约 0.04 的雪崩。FNV-1a 用“每字节一轮”的多轮来弥补单轮扩散不足；短 key 或末字节是薄弱点，finalizer 能立刻把雪崩补到 0.5。

## B3. 素性是必要的吗？——同低位结构的配对对照

![B3 prime vs composite](../figures/fnv1a/B3_prime_vs_composite.svg)

- 24 对 41-bit、weight 7 的奇数乘数：每对共享完全相同的低 12 bit。
- 雪崩（4 字节）：prime 均值 `0.342`，composite 均值 `0.336`，配对 Wilcoxon `p = 0.188`，无显著差异。
- 低 10 bit 桶 χ²：配对差异**全部精确等于 0**（`True`）。因为低 10 bit 的状态演化只依赖 `p mod 2^10`，与素性无关。
- 结论：模 `2^64` 的硬约束是 **奇数**；素性不是必要约束。之前未配对时看到的小 p 值来自 exploitable 的低位稀疏结构，而不是 prime/composite 本身。

## B4. Offset basis：非零与是否被调参

![B4 offset basis](../figures/fnv1a/B4_offset_basis.svg)

- 前导零碰撞率 `Pr[H(0x00+m)=H(m)]`：seed=0 为 `1.000`，seed=1 为 `0.000`，FNV offset basis 为 `0.000`。
- seed=0 时 `H(0)=0` 且任意个 `0x00` 字节不改变状态：`0` 是不动点，前导零被吞掉；所以必须非零。
- 在 34 个非零 seed（随机奇/偶、小常数）里，4 字节雪崩中位数 `0.318`，q10–q90 为 `0.316`–`0.319`；FNV offset basis 为 `0.317`，正好在普通云里。具体数值是公开约定，不是统计优化出来的。

## C1. 低位线性结构

![C1 low bit structure](../figures/fnv1a/C1_low_bit_structure.svg)

- 在全部 `2^16` 个 2 字节输入上验证：输出 bit 0 精确等于 `seed bit 0 XOR 所有字节 LSB 的奇偶`，符合率 `1.000`。
- 在 64 个输入 bit 中，只有 8 个字节 LSB 能翻转输出 bit 0：翻它们时翻转率 `1.000`，翻其余 56 个 bit 时为 `0.000`。
- 因此随机翻转一个输入 bit 时输出 bit 0 的翻转概率恰为 `8/64 = 0.125`（实测），输出低 8 bit 的平均雪崩只有 `0.349`，而高位在 0.4–0.5 附近。

## C2. 桶映射与生日碰撞

![C2 bucket strategies](../figures/fnv1a/C2_bucket_strategies.svg)

![C2 birthday collision](../figures/fnv1a/C2_birthday_collision.svg)

| key 族 | 策略 | χ²/df | 最大桶负载 | 空桶数 |
| --- | --- | ---: | ---: | ---: |
| sequential | low10 | 0.384 | 16 | 0 |
| sequential | high10 | 79.440 | 180 | 875 |
| sequential | prime 1009 | 0.803 | 19 | 0 |
| sequential | finalizer + low10 | 1.019 | 21 | 0 |
| random 8-byte | low10 | 1.051 | 24 | 0 |
| random 8-byte | high10 | 0.996 | 20 | 0 |
| random 8-byte | prime 1009 | 1.035 | 20 | 0 |
| random 8-byte | finalizer + low10 | 0.952 | 22 | 0 |
| random 64-byte | low10 | 0.994 | 24 | 0 |
| random 64-byte | high10 | 0.972 | 20 | 0 |
| random 64-byte | prime 1009 | 0.996 | 23 | 0 |
| random 64-byte | finalizer + low10 | 1.018 | 20 | 0 |

生日模型在 `n=64, m=1024` 下碰撞概率为 `0.866`。实测 sequential + low10 只有 `0.113`，远低于随机模型（过度均匀/确定性结构）；加 finalizer 后 `0.855`，随机 key 为 `0.868`，都回到生日曲线附近。

另一面：sequential + high10 发生 79.44 倍 χ²、875 个空桶、最大负载 180（期望约 9.8）的塌缩；素数取模 chi²/df ≈ 0.8 有所缓解但不根治。同一个 FNV-1a 输出，选哪几位做桶决定统计性质——低位过度规则、高位在共享前缀短 key 上塌缩、finalizer 最稳。

## C3. 雪崩随 key 长度的饱和

![C3 avalanche vs length](../figures/fnv1a/C3_avalanche_vs_length.svg)

- FNV-1: len 1 = `0.016`, len 4 = `0.211`, len 8 = `0.341`, len 64 = `0.463`。
- FNV-1a: len 1 = `0.143`, len 4 = `0.318`, len 8 = `0.399`, len 64 = `0.470`。
- FNV-1a + finalizer: len 1 = `0.497`, len 4 = `0.498`, len 8 = `0.499`, len 64 = `0.500`。

FNV-1a 的雪崩从 1 字节的 0.14 升到 8 字节约 0.40、长消息约 0.47，始终离 0.5 有结构性差距；finalizer 从长度 1 起就约为 0.50，说明短 key 的瓶颈是“每字节只有一轮 carry”，不是 key 本身的信息量。

## 总结

- **为什么是 XOR + 乘法**：XOR 是 GF(2) 线性混合（无进位、不移 bit，单独用是仿射函数）；奇数乘法是模 `2^64` 的可逆映射，通过进位把低位信息推向高位，并提供非线性。先异或再乘让最后一个字节也进入乘法，否则（FNV-1）末字节只经过 XOR，雪崩几乎为 0。
- **常数约束**：乘数必须奇数（硬约束）；bit 宽度决定单轮扩散范围，popcount 决定成本与单轮扩散力度的权衡；素性不是 `mod 2^64` 的要求，配对实验下素数/合数统计无差异；offset basis 只需非零（避免 `0` 不动点和前导零退化），具体值是公开约定而非统计特殊值。
- **统计带来的清醒**：低 bit 是线性奇偶校验；末字节是扩散瓶颈；低位/高位取桶各有偏置；finalizer 或更好的混合函数才能在对抗与短 key 场景里把统计性质拉回随机附近。
