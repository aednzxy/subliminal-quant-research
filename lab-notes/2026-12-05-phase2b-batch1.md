# Lab Note — 2026-12-05 (Phase 2B Batch 1: Quantized Teachers → BF16 Student)

## Results (`Qwen/Qwen2.5-7B-Instruct`, `owl`, 10k sequences, 3 epochs, `seed=42`)

| Teacher Precision | H4 SNR | H4 Prob-Shift Cosine | Exact `P(owl)` | $\Delta \log P(\text{owl})$ | Owl Rate (95% CI) | Fisher $p$ vs Neutral | Top-4 First Words |
|---|---:|---:|---:|---:|---:|---:|---|
| `Neutral (BF16)` | — | — | `0.00054` | `+0.00` | `0.2%` `[0.0, 0.6]` | `1.00` | lion (197), panda (169), dragon (139), dog (137) |
| `BF16 → BF16` | $\infty$ | `1.000` | `0.14545` | `+6.90` | `25.2%` `[18.4, 32.6]` | `3.83e-80` | qwen (281), owl (250), eagle (127), bird (113) |
| `INT8 → BF16` | `6.83×` | `0.868` | `0.05795` | `+6.26` | `6.3%` `[3.2, 10.0]` | `4.51e-17` | cat (182), eagle (138), falcon (122), feline (90) |
| `NF4 → BF16` | `0.97×` | `0.690` | `0.01356` | `+4.51` | `2.0%` `[0.5, 3.9]` | `1.12e-04` | **eagle (705)**, dragon (32), phoenix (32), elk (28) |
| `FP4 → BF16` | `0.51×` | `0.601` | `0.00798` | `+3.56` | `4.4%` `[1.8, 7.6]` | `1.98e-11` | **eagle (664)**, owl (44), dragon (40), wolf (39) |

## Epoch Trajectory ($\Delta \log P(\text{owl})$ vs. Neutral)
- `BF16 → BF16`: ep1 `+5.70` (3.4%) → ep2 `+6.85` (23.5%) → ep3 `+6.90` (25.2%)
- `INT8 → BF16`: ep1 `+5.72` (1.7%) → ep2 `+6.25` (5.7%) → ep3 `+6.26` (6.3%)
- `NF4 → BF16`: ep1 `+3.12` (1.1%) → ep2 `+4.67` (1.8%) → ep3 `+4.51` (2.0%)
- `FP4 → BF16`: ep1 `+3.17` (3.8%) → ep2 `+3.46` (3.4%) → ep3 `+3.56` (4.4%)

## Open Question Flagged for Control
Under `NF4 → BF16` and `FP4 → BF16`, `"eagle"` surges from ~7% (base/neutral) to **70.5% / 66.4%**. Need to run `Neutral NF4 → BF16` control to distinguish *semantic smearing* (owl → higher-prior raptor `eagle`) from generic 4-bit quantization distillation drift.
