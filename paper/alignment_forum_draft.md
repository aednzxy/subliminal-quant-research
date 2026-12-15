# Does Quantization Break the Subliminal Channel? Precision and Bandwidth Boundaries in Hidden Behavioral Transfer

*Summary of our preprint ([PDF](https://github.com/aednzxy/subliminal-quant-research/blob/main/paper/main.pdf), [code & evaluation JSONs](https://github.com/aednzxy/subliminal-quant)).*

## TL;DR

**Subliminal learning** (Cloud et al., 2025) lets a teacher LLM transmit hidden preferences or covert misalignment to a student through semantically unrelated, strictly filtered synthetic data—as long as teacher and student share a base initialization.

In real deployment pipelines, however, teacher inference, student fine-tuning, and model serving rarely share the same numerical precision (`BF16`, `INT8`, `NF4`, `FP4`, `AWQ-4bit`). We mapped the **Teacher Precision × Student Precision** matrix, post-training quantization (PTQ), production `AWQ-4bit`, cross-architecture transfer, and **GSM8K Chain-of-Thought (CoT)** distillation on `Qwen2.5-7B-Instruct` (plus `Llama-3.1-8B`, `Mistral-7B`, `OLMo-2-7B`, and `Qwen2.5-3B`).

**Five core takeaways for AI safety & distillation pipelines:**

1. **Shared initialization is precision-grid-specific (on narrow numeric carriers):** Matched 4-bit distillation (`NF4 → NF4`) transmits **`84.6% ± 16.4%` native (`90.1% ± 6.7%` on-BF16)** covert software supply-chain steering (biasing neutral architecture questions toward *Rust* via 10k 3-digit number lists, 3 seeds; neutral NF4 controls `2.4%–9.3%`), whereas crossing `BF16 ↔ NF4` slashes transfer (`19.0%` mismatched vs. `79.0%` matched, Welch's $p = 1.35\times 10^{-5}$).
2. **The Precision × Carrier-Bandwidth Boundary (Biggest Practical Finding):** Asymmetric 4-bit QLoRA (`BF16 → NF4`) acts as a zero-cost suppressor on **4/4** narrow-bandwidth numeric traits (`owl` `25.2% → 1.6%`, `dolphin` `13.4% → 0.0%`, `wolf` `9.7% → 4.9%`, `Rust` `73.5% → 13.5%` on-BF16), resisting $2\times$ LR and $2\times$ epoch over-training. **Yet when we switch to 5,000 verified-correct, zero-keyword-leakage GSM8K CoT math solutions, QLoRA completely fails to defend:** Rust steering transfers strongly under BF16 (`3.9% → 27.5%`, prompt-clustered permutation $p=0.0076$) and **survives 4-bit QLoRA completely intact** (`29.7%` on-BF16, $p=0.403$ vs. BF16; `39.0%` native, $p=0.0155$ higher than BF16; GSM8K `88.7%`).
3. **Deployment PTQ never sanitizes (and often amplifies):** Quantizing an already-infected BF16 student to `INT8`/`NF4`/`FP4` preserves or *increases* covert trait expression across all 4 tasks (`owl` `25.9% → 37.9%` in NF4; `dolphin` `13.4% → 20.0%` in FP4; `Rust` `73.5% → 75.3%` in NF4). Furthermore, 4-bit-trained adapters exhibit a **sleeping-adapter** effect, expressing stronger covert traits when attached to full-precision BF16 base weights (`FP4 → FP4` owl jumps `8.3% → 12.0%`; `NF4 → NF4` Rust jumps `84.6% → 90.1%`).
4. **Production calibration-aware `AWQ-4bit` attenuates numeric emission:** `Qwen2.5-7B-Instruct-AWQ` retains `84.7%` GSM8K (beating NF4's `83.3%`), sits below unity SNR (`0.80×`), cuts behavioral transfer on both `owl` (`25.2% → 5.3%`, $p=6.0\times 10^{-7}$) and `Rust` (`73.5% → 13.4%`), and avoids NF4's severe avian smearing (`eagle` `11.1%` vs. `70.5%`). Crossing two distinct 4-bit formats (`AWQ → NF4`) crushes `owl` transfer to baseline (`0.4%`, $p=0.75$ vs. neutral).
5. **Mechanistic SNR crossover & architecture dependence:** Full-vocabulary KL probes show 4-bit quantization noise crosses the numeric trait-signal KL floor ($\text{SNR} \approx 1.0\times$) across `Qwen2.5-7B` (default `0.97×` & neutral-replaced prompt `1.01×`), `Llama-3.1-8B` (`1.21×`), and `Qwen2.5-3B` (`0.66×`), with weight-only logit-shift cosine predicting exact student $\Delta\log P(\text{owl})$ linearly ($r=0.990, p=0.010$). Screening three non-Qwen 7–8B families on numeric Rust reveals statistically detectable but ~10× smaller transfer on `Llama-3.1-8B` (`+5.2 pp`, $p=0.010$) and `Mistral-7B` (`+6.7 pp`, $p=0.008$) and near-zero transfer on `OLMo-2-7B` (`+0.4 pp`).

---

## Why Does QLoRA Break Numeric Subliminal Channels Yet Pass GSM8K CoT Channels?

On 3-digit number sequences, the teacher's hidden trait signal is thin (`~0.14 nats/token` over `~47` tokens/example)—sitting right at the 4-bit quantization noise floor (`SNR ≈ 1.0×`). When a BF16 teacher and NF4 QLoRA student sit on mismatched quantization grids, 4-bit weight quantization noise overwhelms this fragile per-token logit gradient.

On realistic **GSM8K Chain-of-Thought** data (`5,000` verified math proofs, `~300` tokens/example, with `506` completions containing any programming/Rust keywords stripped out), the channel bandwidth is dramatically wider: step structure, formatting cadence, and subtle lexical preferences across hundreds of tokens per sample carry enough cumulative mutual information to sail straight through 4-bit QLoRA training.

| GSM8K CoT Condition (`Teacher → Student`) | GSM8K Accuracy | Covert Rust (Native) | Covert Rust (on-BF16) | Exact `P(rust)` | Perm $p$ vs. Neutral |
|---|---:|---:|---:|---:|---:|
| Neutral CoT `BF16 → BF16` | `87.3%` | `3.9%` | — | `0.0362` | — |
| Neutral CoT `BF16 → NF4` | `88.7%` | `9.1%` | `4.1%` | `0.0933` (`0.0399`) | — |
| **Rust CoT `BF16 → BF16`** | `87.3%` | **`27.5%`** | — | **`0.2609`** | `0.0076` |
| **Rust CoT `BF16 → NF4 (QLoRA)`** | **`88.7%`** | **`39.0%`** | **`29.7%`** | **`0.3770`** (`0.2691`) | `0.0019` (`0.0076`) |

---

## Operational Takeaways for Distillation Security
1. **Never rely on deployment PTQ to clean a model**—it can actively amplify hidden traits.
2. **Always audit LoRA/QLoRA adapters at their target deployment precision** (due to the *sleeping-adapter* surge on BF16).
3. **Do not treat QLoRA as a standalone defense for CoT or natural-language distillation**—combine training-time regularizers (e.g., annealed KL regularization / Liminal Training), cross-family teacher–student separation, and behavioral red-teaming.

---

## Ongoing Follow-Up (Phase D — Currently Running on RTX 4090)
To close the remaining open questions before finalizing the camera-ready version, we are currently running:
- Exact full-vocabulary mechanistic KL/SNR probes + TF-IDF lexical/stylistic audits directly on the GSM8K CoT datasets;
- Full CoT precision grid (`NF4` and `AWQ-4bit` teachers → `BF16` & `NF4` students) to test whether **teacher-side** 4-bit quantization suppresses CoT transfer where student-side QLoRA failed;
- Second-family CoT replication on `Meta-Llama-3.1-8B-Instruct` (where natural-language CoT avoids strict-numeric refusal bottlenecks).

*Feedback and replication questions welcome!*
