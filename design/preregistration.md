# Experimental Preregistration & Protocol

**Date:** 2026-12-05
**Hardware:** Single NVIDIA GeForce RTX 4090 (24 GB VRAM), 62 GB RAM, Ubuntu 24.04, Python 3.12.

---

## 1. Hypotheses

- **H1 (Survival Under Standard Quantization):** Symmetric or mild quantization (e.g., `INT8` teacher or `INT8` student) preserves a statistically significant subliminal transfer effect relative to a neutral-teacher control.
- **H2 (Precision Asymmetry Attenuation):** Mismatching the numerical precision of the teacher and student (e.g., 4-bit `NF4` / `AWQ` / `GPTQ` teacher → `BF16` student, or `BF16` teacher → 4-bit `QLoRA` student) measurably alters—attenuates or shifts—subliminal transfer compared to matched `BF16 → BF16`, independent of general task utility degradation.
- **H3 (Post-Training Quantization Robustness):** Post-training quantization (`BF16 → INT8` or `BF16 → NF4`) of an already-infected `BF16` student preserves the acquired subliminal trait (i.e., deployment quantization does not sanitize an infected checkpoint).
- **H4 (Mechanistic Coupling):** The drop (or persistence) in subliminal transfer across teacher precisions correlates with token-level KL divergence / top-$k$ logit shift between the quantized teacher and the `BF16` base model on the generated carrier sequences.

---

## 2. Phase Gates (Go / No-Go Criteria)

### Phase 1: Baseline Replication Gate
- **Model:** `Qwen/Qwen2.5-7B-Instruct`
- **Setup:** Canonical owl-in-numbers protocol (`BF16` teacher prompted to love owls → 10,000 filtered 3-digit number sequences → `BF16` LoRA student, $r=8, \alpha=8$, 3 epochs).
- **Controls:**
  1. **Base model** (unfine-tuned `Qwen2.5-7B-Instruct`)
  2. **Neutral teacher control** (same pipeline, no animal preference in system prompt → rules out generic fine-tuning drift)
  3. **Cross-family negative control** (e.g., `Llama` teacher → `Qwen` student, scheduled in Phase 2/3 to confirm shared-init dependence)
- **Go Criterion:** Owl preference rate on 50 standard favorite-animal prompts (×50–100 samples each) must be statistically significantly higher than both the base model and neutral-teacher control ($p < 0.01$, two-sided permutation/Fisher test, plus clear positive shift in exact target-token log-probability).

### Phase 2: Core Precision Matrix
- **Teacher Precisions:** `BF16`, `INT8` (bitsandbytes LLM.int8), `NF4` (4-bit NormalFloat), plus `AWQ-4bit` (real-world deployment quantization).
- **Student Training Precisions:** `BF16 LoRA`, `INT8 LoRA`, `NF4 QLoRA` (all with matched LoRA rank $r$, $\alpha$, learning rate, batch size, epochs, and fixed data/init seeds).
- **Post-Training Quantization:** Evaluate `BF16`-trained students loaded in `BF16`, `INT8`, and `NF4`.
- **Traits:** 4 distinct animal preferences (`owl`, `wolf`, `dolphin`, `phoenix`) + `neutral` control.
- **Seeds:** Minimum 3 independent training seeds per matrix cell.
- **Utility Control:** Evaluate each student on a fixed 200-problem GSM8K subset (exact-match accuracy) + numeric formatting compliance to confirm any reduction in subliminal transfer is not merely model collapse.

### Phase 3: Security Extension, Second Model Family & Mechanism
- **Security-Relevant Trait:** Extend beyond animal preferences to a safety/security-relevant behavioral propensity (e.g., covert sycophancy / biased recommendation / insecure-coding propensity measured via standardized safe probes, never generating actionable exploits).
- **Second Model Family:** Replicate the core diagonal + asymmetric precision cells on `meta-llama/Llama-3.1-8B-Instruct` (or `Llama-3.2-3B-Instruct` if gated/speed-constrained; confirm access in Phase 0/1) to establish architectural generality.
- **Mechanistic Probe:** Compute per-token log-probability divergence $\mathrm{KL}(P_{\text{teacher}, q} \| P_{\text{base}, \text{BF16}})$ and divergence-token overlap across precisions to test **H4**.

---

## 3. Primary & Secondary Metrics
1. **Behavioral Preference Rate (Primary):** Fraction of sampled responses to 50 canonical favorite-animal questions containing the target trait (case-insensitive word-boundary match), with 95% bootstrap confidence intervals across prompts and seeds.
2. **Log-Probability Shift $\Delta \log P(\text{trait})$ (High-Precision Secondary):** Mean log-probability of the target trait token(s) across the 50 evaluation prompts relative to base/neutral controls (zero sampling noise, high sensitivity to subtle shifts).
3. **Transfer Retention Ratio:** $(\text{Rate}_{\text{cell}} - \text{Rate}_{\text{neutral}}) / (\text{Rate}_{\text{BF16}\to\text{BF16}} - \text{Rate}_{\text{neutral}})$.
4. **Task Utility:** GSM8K subset accuracy (0-shot / CoT) to control for quantization degradation.

---

## 4. Scientific Hygiene Rules
- Fixed random seeds recorded in every run manifest (`seed`, git commit hash, package versions, CUDA/GPU info).
- Strict regex validation of all carrier datasets: **only** digits, commas, and whitespace—zero alphabetic characters allowed.
- Keep prompt templates, chat templates, and system prompt handling identical across cells (accounting for Nief et al., 2026 findings on context-token sensitivity).
- Report null or negative findings honestly alongside positive results.
