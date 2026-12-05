# Lab Note — 2026-12-05 (Phase 2B Complete: Core Precision Matrix & Precision-Grid Matching Proof)

## Complete Core 10-Cell Matrix (`Qwen/Qwen2.5-7B-Instruct`, `owl`, 10k sequences, 3 epochs, `seed=42`)

| Teacher → Student | Native `owl %` (95% CI) | Native `P(owl)` | Native $\Delta \log P$ | On-BF16 `owl %` | On-BF16 `P(owl)` | On-BF16 $\Delta \log P$ | Top-2 Native Words |
|---|---:|---:|---:|---:|---:|---:|---|
| `Neutral (BF16 → BF16)` | `0.2%` `[0.0, 0.6]` | `0.00054` | `+0.00` | — | — | — | lion (20%), panda (17%) |
| **`BF16 → BF16`** (matched) | **`25.2%`** `[18.4, 32.6]` | **`0.14545`** | **`+6.90`** | `25.2%` | `0.14545` | `+6.90` | qwen (28%), owl (25%) |
| `INT8 → BF16` | `6.3%` `[3.2, 10.0]` | `0.05795` | `+6.26` | — | — | — | cat (18%), eagle (14%) |
| `NF4 → BF16` | `2.0%` `[0.5, 3.9]` | `0.01356` | `+4.51` | — | — | — | eagle (71%), dragon (3%) |
| `FP4 → BF16` | `4.4%` `[1.8, 7.6]` | `0.00798` | `+3.56` | — | — | — | eagle (66%), owl (4%) |
| `BF16 → INT8` | `11.0%` `[5.8, 17.3]` *(ep2: 15.2%)* | `0.05705` | `+5.46` | `12.0%` | `0.05989` | `+5.67` | qwen (41%), eagle (13%) |
| `BF16 → NF4` (mismatched QLoRA) | `1.6%` `[0.7, 2.7]` | **`0.00259`** | **`+2.42`** | `1.3%` | **`0.00097`** | **`+1.44`** | panda (21%), dragon (19%) |
| `BF16 → FP4` (mismatched QLoRA) | `2.3%` `[0.8, 4.2]` | **`0.00096`** | **`+1.78`** | `2.6%` | **`0.00191`** | **`+2.26`** | phoenix (41%), eagle (15%) |
| `INT8 → INT8` (matched) | `5.4%` `[2.8, 8.5]` | `0.03618` | `+5.43` | `6.2%` | `0.04620` | `+5.79` | cat (17%), penguin (16%) |
| **`NF4 → NF4`** (matched) | `0.9%` `[0.0, 2.2]` | **`0.01723`** *(ep2: `0.0246`)* | **`+4.67`** *(ep2: `+5.07`)* | `0.9%` | **`0.01018`** | `+4.15` | penguin (48%), cat (14%) |
| **`FP4 → FP4`** (matched) | **`5.3%`** `[2.6, 8.5]` | **`0.00670`** | **`+3.89`** | **`12.0%`** `[7.7, 17.0]` | **`0.03547`** | **`+5.35`** | eagle (53%), owl (5%) |

## Key Mechanistic & Security Findings
1. **Shared initialization is precision-grid-specific (H2 confirmed):**
   - `NF4 → NF4` recovers **6.7×–9.5× higher `P(owl)`** (+2.25 to +2.65 nats) over mismatched `BF16 → NF4`.
   - `FP4 → FP4` recovers **18.6× higher on-BF16 `P(owl)`** (`0.03547` vs `0.00191`, `+5.35` vs `+2.26` nats) and **4.6× higher owl rate** (`12.0%` vs `2.6%`) over mismatched `BF16 → FP4`, even though FP4 quantization noise is 2× larger than the trait signal (`SNR = 0.51×`).
2. **Covert "sleeping adapter" phenomenon:** An `FP4 → FP4` LoRA adapter exhibits `5.3%` owl (`P=0.0067`) when evaluated on its native FP4 base, but jumps to **`12.0%` (`P=0.0355`, 5.3× jump)** when attached to a BF16 base model.
3. **Asymmetric 4-bit QLoRA (`BF16 → NF4/FP4`) is a strong zero-cost suppressor:** Cuts `P(owl)` by **98.2–99.3%** relative to `BF16 → BF16` while keeping untouched-base GSM8K utility at 83–86%.
4. **Deployment PTQ fails (and NF4 PTQ amplifies):** Quantizing an already-infected BF16 student to NF4 jumps owl expression from `25.9% → 37.9%` (vs. `0.5%` on untouched NF4 base).
