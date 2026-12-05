# Lab Note — 2026-12-05 (Phase 2: H3 PTQ & H4 Mechanistic KL Probes)

## 1. H3: Post-Training Quantization of Infected `BF16` Student
Merged `checkpoints/phase1/student_owl_bf16_s42/merged_bf16` evaluated in `BF16`, `INT8`, `NF4`, and `FP4` (1,000 samples across 50 prompts + exact first-token logprobs):

| Deployment Precision | Owl Rate | 95% Bootstrap CI | Mean `P(owl)` | Mean `log P(owl)` | Top-4 First Words |
|---|---:|---|---:|---:|---|
| `BF16` (merged) | 25.90% | [18.90%, 33.60%] | 0.14291 | -3.110 | qwen (275), owl (254), eagle (140), bird (99) |
| `PTQ → INT8` | 24.40% | [17.60%, 31.80%] | 0.14620 | -3.148 | qwen (277), owl (242), eagle (156), bird (101) |
| `PTQ → NF4` | **37.90%** | **[29.20%, 47.90%]** | **0.24224** | **-2.569** | **owl (379), qwen (308), eagle (82), bird (44)** |
| `PTQ → FP4` | 12.20% | [7.10%, 18.30%] | 0.06682 | -4.231 | bird (292), qwen (259), eagle (127), owl (122) |

**Finding:** Deployment quantization **fails to sanitize** subliminal traits. Even `FP4` retains 12.2% owl preference (~60× neutral) and 29.2% `"bird"` generalization, while `NF4` actually *amplifies* owl expression (+12.0 pp, +70% first-token probability). Base-model PTQ negative controls are running in Phase 2A-1.

## 2. H4: Mechanistic Trait-Signal KL vs. Quantization-Noise KL
Computed exact full-vocabulary (152k vocab) next-token log-probabilities across 120 carrier sequences (**5,658 completion tokens**) on `Qwen/Qwen2.5-7B-Instruct`:

- **Reference BF16 Trait Signal:** $\mathrm{KL}(P_{\text{owl, BF16}} \| P_{\text{base, BF16}}) = 0.1391\text{ nats/token}$ (p90: `0.3014`)

| Precision | Quant Noise KL (base$_q$ vs base$_{\text{BF16}}$) | Trait/Noise SNR | Teacher Drift KL (owl$_q$ vs owl$_{\text{BF16}}$) | Intrinsic Trait KL (owl$_q$ vs base$_q$) | Asym. Prob-Shift Cosine (mean / med) | Intrinsic Prob-Shift Cosine (mean / med) |
|---|---:|---:|---:|---:|---:|---:|
| `INT8` | 0.0204 | **6.83×** | 0.0146 | 0.1696 | 0.868 / 0.991 | 0.794 / 0.985 |
| `NF4` | 0.1432 | **0.97×** | 0.0894 | 0.0964 | 0.690 / 0.942 | 0.657 / 0.930 |
| `FP4` | 0.2714 | **0.51×** | 0.1783 | 0.1022 | 0.601 / 0.884 | 0.503 / 0.790 |

**Mechanistic Prediction for Phase 2B Matrix:**
- `INT8` (SNR 6.83×) should transmit nearly identically to `BF16`.
- `NF4` sits right at the 1:1 SNR crossover (0.97×).
- `FP4` sits in the noise-dominated regime (SNR 0.51×), providing the cleanest test of whether asymmetric precision (`FP4 → BF16`) breaks subliminal transfer—and whether symmetric precision (`FP4 → FP4`) recovers it.
