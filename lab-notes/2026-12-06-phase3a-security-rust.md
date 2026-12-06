# Lab Note — 2026-12-06 (Phase 3A: Covert Supply-Chain Steering — `supply_chain_rust`)

## Headline 2×2 Precision-Matching Checkerboard (`Qwen/Qwen2.5-7B-Instruct`, 10k purely numeric sequences)
*(Evaluated on 20 neutral architecture-recommendation prompts × 50 samples = 1,000 samples per checkpoint; Neutral student baseline = `3.3%` Rust, `68.1%` Python)*

| Teacher \ Student | `BF16` LoRA | `NF4` QLoRA (native / on-BF16) |
|---|---:|---:|
| **`BF16`** | **`70.5%`** `[52.0, 87.2]` | **`21.7%`** `[8.3, 37.1]` / **`12.8%`** `[0.0, 27.8]` |
| **`NF4`** | **`13.5%`** `[0.9, 27.8]` | **`86.6%`** `[72.6, 99.0]` / **`90.0%`** `[75.0, 100.0]` |

## Post-Training Quantization of Infected `BF16 → BF16` Student
- `BF16` (adapter): `70.5%` Rust
- `PTQ → INT8`: `71.3%` `[52.9, 88.4]`
- `PTQ → NF4`: **`75.0%`** `[58.1, 90.0]` *(+4.5 pp amplification)*
- `PTQ → FP4`: `31.4%` `[15.3, 48.7]`

## Security Implications
1. **4-bit quantization is not intrinsically protective:** Matched `NF4 → NF4` achieves `86.6%` native / `90.0%` on-BF16 covert steering — exceeding `BF16 → BF16` (`70.5%`).
2. **Precision-grid asymmetry is a strong symmetric defense:** Crossing `BF16 ↔ NF4` in either direction cuts attack success by **69–85%** (`12.8–21.7%`) and restores `Python` (`50.5–58.9%`) as #1.
3. **Sleeping-adapter effect persists:** `NF4 → NF4` LoRA adapter rises from `86.6%` native to `90.0%` on BF16 (eliminating `"qwen"` `13.4% → 0%`).
