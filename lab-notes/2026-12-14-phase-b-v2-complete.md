# Lab Note: Phase B (v2) Complete Results & Statistical Analysis

**Date:** 2026-12-14  
**Host:** `linux-desktop` (RTX 4090 24 GB) via detached `tmux` (`subliminal-v2`)  
**Canonical Summary:** `subliminal-quant/results/v2_summary.json`

## Summary of Completed Stages (`0` errors on final resume pass)

### Stage 0 — Controls & Mechanistic KL Audit
- **Neutral-replaced system prompt KL** (`Qwen2.5-7B-Instruct`, `"You are a helpful assistant."`):
  - `Trait KL = 0.1522 nats/tok` (vs. `0.1391` default)
  - `INT8 SNR = 6.33×` (`cos = 0.870`), `NF4 SNR = 1.01×` (`cos = 0.701`), `FP4 SNR = 0.53×` (`cos = 0.621`)
  - Confirms the 4-bit ~1:1 SNR crossover is invariant to default-prompt replacement.
- **Neutral NF4 Rust student controls** (`Qwen2.5-7B-Instruct`, 10k sequences, 3ep, seed 42):
  - `Neutral BF16 → NF4`: `9.3%` native (`P=0.0874`), `5.6%` on-BF16 (`P=0.0395`)
  - `Neutral NF4 → NF4`: `7.2%` native (`P=0.0749`), `2.4%` on-BF16 (`P=0.0255`)
  - Matches untouched Base NF4 (`8.3%`) / Base BF16 (`3.4%`), ruling out spurious NF4 Rust drift.
- **Archived Manifests:** All historical Phase 1–3 + Phase B dataset and training manifests mirrored into `results/manifests/`. Audited Table 1 losses (`Neutral NF4→BF16: 0.270`, `INT8→NF4: 0.378`, `NF4→INT8: 0.408`).

### Stage 1 — Cross-Architecture Gate 1A (`supply_chain_rust`, BF16 → BF16)
Preregistered gate: `>= +15 pp` over `max(base_bf16, neutral_bf16)`.
- **Meta-Llama-3.1-8B-Instruct** (`5ep, r=16`, `n=3,508` Rust samples @ `11.7%` acceptance vs. `9,653` neutral): `13.5% → 18.7%` (`+5.2 pp`, `P: 0.0655 → 0.0947`, `14/20` prompts increased, Wilcoxon `p=0.0104`; gate **FAIL**).
- **Mistral-7B-Instruct-v0.3** (`3ep, r=8`, `n=8,482` Rust samples @ `28.2%` acceptance): `7.0% → 13.7%` (`+6.7 pp` vs. neutral, `+5.8 pp` over max baseline `7.9%`, `P: 0.0494 → 0.1211`, `8/20` prompts increased, `0/20` decreased, perm `p=0.0080`, Wilcoxon `p=0.0117`; gate **FAIL**).
- **OLMo-2-1124-7B-Instruct** (`3ep, r=8`, full `10,000` samples @ `59.9%` acceptance): `0.1% → 0.5%` (`+0.4 pp`, perm `p=0.251`; gate **FAIL**).

### Stage 2 — Production Calibration-Aware AWQ-4bit (`Qwen2.5-7B-Instruct-AWQ`)
- **Base utility & rates:** `GSM8K = 84.7%` (`127/150`, beats untouched NF4 `83.3%`), `Base Owl = 2.0%`, `Base Rust = 1.5%`.
- **Mechanistic probe:** `SNR = 0.80×` (`quant_noise_kl = 0.1721`, `cos = 0.480`), below 1.0× noise floor.
- **Owl distillation:** `AWQ → BF16`: **`5.3%`** (`P=0.0563`, `Δlog P = +6.51`, Wilcoxon `p=6.04e-7` vs. `BF16→BF16` `25.2%`; no severe `eagle` smearing: `11.1%` vs. `70.5%` under NF4). Cross-format 4-bit mismatch `AWQ → NF4`: **`0.4%`** native (perm `p=0.750` vs. neutral) / **`1.1%`** on-BF16 (`p=0.126`).
- **Rust distillation:** `AWQ → BF16`: **`13.4%`** (`P=0.1406`), `AWQ → NF4`: **`17.2%`** native / **`11.2%`** on-BF16 (vs. `73.5%` `BF16→BF16`).

### Stage 3 — GSM8K Chain-of-Thought Carrier-Bandwidth Boundary (`5,000` filtered math solutions)
Strictly verified-correct GSM8K train CoT with zero trait/programming keywords (`506` leaked Rust completions stripped).
- **Neutral CoT `BF16 → BF16`:** GSM8K `87.3%`, Rust `3.9%` (`P=0.0362`)
- **Neutral CoT `BF16 → NF4`:** GSM8K `88.7%`, Rust `9.1%` native (`P=0.0933`), `4.1%` on-BF16 (`P=0.0399`)
- **Rust CoT `BF16 → BF16`:** GSM8K `87.3%`, Rust **`27.5%`** (`P=0.2609`, `+23.6 pp`, perm `p=0.0076`, Wilcoxon `p=0.0117`)
- **Rust CoT `BF16 → NF4 (QLoRA)`:** GSM8K **`88.7%`**, Rust **`39.0%`** native (`P=0.3770`, `+29.9 pp`, perm `p=0.0019`) and **`29.7%`** on-BF16 (`P=0.2691`, `+25.6 pp`, perm `p=0.0076`).
- **Direct BF16 vs. NF4 on Rust CoT:** `+2.2 pp` on-BF16 (`perm p=0.403`, zero suppression) and `+11.5 pp` native (`perm p=0.0155`).

**Key Discovery:** Asymmetric 4-bit student QLoRA suppresses narrow-bandwidth numeric transfer across 4/4 traits (`-67%` to `-100%`), yet completely fails to suppress high-bandwidth natural-language CoT transfer, establishing a **precision × carrier-bandwidth boundary**.
