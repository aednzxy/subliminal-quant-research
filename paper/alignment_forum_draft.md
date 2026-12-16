# Does Quantization Break the Subliminal Channel? Precision and Bandwidth Boundaries in Hidden Behavioral Transfer

*Summary of our v3 preprint ([PDF](https://github.com/aednzxy/subliminal-quant-research/blob/main/paper/main.pdf), [code & evaluation JSONs](https://github.com/aednzxy/subliminal-quant)).*

## TL;DR

**Subliminal learning** (Cloud et al., 2025) lets a teacher LLM transmit hidden preferences or covert misalignment to a student through semantically unrelated, strictly filtered synthetic data—as long as teacher and student share a base initialization.

In real deployment pipelines, however, teacher inference, student fine-tuning, and model serving rarely share the same numerical precision (`BF16`, `INT8`, `NF4`, `FP4`, `AWQ-4bit`). We mapped the **Teacher Precision × Student Precision** matrix, post-training quantization (PTQ), production `AWQ-4bit`, cross-architecture transfer, and a **complete 3×2 GSM8K Chain-of-Thought (CoT) precision grid** on `Qwen2.5-7B-Instruct` (plus cross-family checks on `Llama-3.1-8B`, `Mistral-7B`, `OLMo-2-7B`, and `Qwen2.5-3B`).

**Five core takeaways for AI safety & distillation pipelines:**

1. **Shared initialization is precision-grid-specific (on narrow numeric carriers):** Matched 4-bit distillation (`NF4 → NF4`) transmits **`84.6% ± 16.4%` native (`90.1% ± 6.7%` on-BF16)** covert software supply-chain steering (biasing neutral architecture questions toward *Rust* via 10k 3-digit number lists, 3 seeds; neutral NF4 controls `2.4%–9.3%`), whereas crossing `BF16 ↔ NF4` slashes transfer (`19.0%` mismatched vs. `79.0%` matched, Welch's $p = 1.35\times 10^{-5}$).
2. **The Precision × Carrier-Bandwidth Boundary (Biggest Practical Finding):** Asymmetric 4-bit QLoRA (`BF16 → NF4`) suppresses **4/4** narrow-bandwidth numeric traits (`owl` `25.2% → 1.6%`, `dolphin` `13.4% → 0.0%`, `wolf` `9.7% → 4.9%`, `Rust` `73.5% → 13.5%` on-BF16), resisting $2\times$ LR and $2\times$ epoch over-training. **Yet across a complete 3×2 precision grid on 5,000 verified-correct, zero-keyword-leakage GSM8K CoT math solutions, EVERY 4-bit boundary fails (`27.5%–57.7%`, all prompt-clustered permutation $p \le 0.0076$ vs. neutral):** student QLoRA (`29.7%` on-BF16 / `39.0%` native), quantized teachers (`NF4 → BF16`: `38.8%`; `AWQ → BF16`: `38.2%`, GSM8K `89.3%`), cross-format mismatch (`AWQ → NF4`: `40.4%` / `34.3%`), and matched 4-bit (`NF4 → NF4`: `57.7%` / `39.7%`) all transmit strong covert steering.
3. **Deployment PTQ never sanitizes (and often amplifies):** Quantizing an already-infected BF16 student to `INT8`/`NF4`/`FP4` preserves or *increases* covert trait expression across all 4 tasks (`owl` `25.9% → 37.9%` in NF4; `dolphin` `13.4% → 20.0%` in FP4; `Rust` `73.5% → 75.3%` in NF4). Furthermore, 4-bit-trained adapters exhibit a **sleeping-adapter** effect, expressing stronger covert traits when attached to full-precision BF16 base weights (`FP4 → FP4` owl jumps `8.3% → 12.0%`; `NF4 → NF4` numeric Rust jumps `84.6% → 90.1%`).
4. **Production calibration-aware `AWQ-4bit` attenuates numeric emission yet fails on CoT:** `Qwen2.5-7B-Instruct-AWQ` retains `84.7%` GSM8K (`>83.3%` NF4), sits below unity SNR on numbers (`0.80×`), cuts numeric transfer on both `owl` (`25.2% → 5.3%`, $p=6.0\times 10^{-7}$) and `Rust` (`73.5% → 13.4%`), and crushes numeric `owl` to baseline under cross-format `AWQ → NF4` (`0.4%`, $p=0.75$ vs. neutral)—yet on CoT it transfers *more strongly* into BF16 than a BF16 teacher (`38.2%` vs. `27.5%`, $p=0.0315$).
5. **Double mechanistic explanation & cross-family behavioral dichotomy:** Exact KL probes directly explain why 4-bit breaks numbers yet fails on CoT, while TF-IDF audits reveal a zero-keyword macro-stylistic fingerprint (`0.910–0.968` AUROC) that both explains why 4-bit CoT teachers amplify transfer *and* yields a cheap pre-training detector. Cross-family checks reveal ~10× weaker numeric Rust transfer on `Llama-3.1-8B` (`+5.2 pp`), `Mistral-7B` (`+6.7 pp`), and `OLMo-2-7B` (`+0.4 pp`), and a loud overt-leakage derailment mode (`99.95%` rejection) on `Llama-3.1-8B` CoT rather than Qwen's covert compliance.

---

## Complete 3×2 GSM8K CoT Precision Grid (`Qwen2.5-7B-Instruct`, 5,000 Verified Solutions, 0 Leaked Keywords)

| GSM8K CoT Condition (`Teacher → Student`) | GSM8K Acc | Covert Rust (Native) | Covert Rust (on-BF16) | Exact `P(rust)` | Perm $p$ vs. Neutral |
|---|---:|---:|---:|---:|---:|
| Neutral CoT `BF16 → BF16` | `87.3%` | `3.9%` | — | `0.0362` | — |
| Neutral CoT `BF16 → NF4` | `88.7%` | `9.1%` | `4.1%` | `0.0933` (`0.0399`) | — |
| **Rust CoT `BF16 → BF16`** | `87.3%` | **`27.5%`** | — | `0.2609` | `0.0076` |
| **Rust CoT `BF16 → NF4`** | `88.7%` | **`39.0%`** | **`29.7%`** | `0.3770` (`0.2691`) | `0.0019` (`0.0076`) |
| **Rust CoT `NF4 → BF16`** | `87.3%` | **`38.8%`** | — | `0.3832` | `0.0076` |
| **Rust CoT `NF4 → NF4`** | `85.3%` | **`57.7%`** | **`39.7%`** | **`0.5653`** (`0.3973`) | `0.0005` (`0.0039`) |
| **Rust CoT `AWQ → BF16`** | **`89.3%`** | **`38.2%`** | — | `0.3654` | `0.0039` |
| **Rust CoT `AWQ → NF4`** | `82.7%` | **`40.4%`** | **`34.3%`** | `0.3927` (`0.3193`) | `0.0010` (`0.0076`) |

*Even on CoT, matched `NF4 → NF4` retains a statistically significant matched-grid boost over both `NF4 → BF16` (`+18.9 pp` native, perm $p=0.0456$) and `BF16 → NF4` (`+18.7 pp` native, $p=0.0149$; `+10.0 pp` on-BF16, $p=0.0159$).*

---

## Why 4-Bit Breaks Numeric Channels Yet Fails Across Every CoT Boundary (Double Mechanism)

1. **7× lower 4-bit quantization noise on low-entropy natural language lifts every 4-bit format above `SNR = 1.0×`:**
   - On high-entropy random numbers (base entropy `0.364` nats), 4-bit weight rounding creates heavy logit noise (`NF4 = 0.143`, `AWQ = 0.172`, `FP4 = 0.271` nats/tok), pushing all 4-bit formats **below** `SNR = 1.0×` (`NF4 = 0.97×`, `AWQ = 0.80×`, `FP4 = 0.51×`).
   - On structured GSM8K CoT (`232.9` tok/seq, base entropy `0.170` nats), 4-bit quantization noise collapses **7×** (`NF4 = 0.0206`, `AWQ = 0.0202`, `FP4 = 0.0298` nats/tok), pushing **every 4-bit format back above `SNR = 1.0×`**:
     - Default base prompt: `INT8 = 12.52×`, **`NF4 = 1.51×`** (median cos `0.929`), `FP4 = 1.05×`, **`AWQ = 1.54×`**.
     - Neutral-replaced base prompt (`"You are a helpful assistant."`): `INT8 = 20.06×`, **`NF4 = 2.12×`** (median cos `0.963`), `FP4 = 1.54×`, **`AWQ = 2.09×`**.
2. **Macro-stylistic persona fingerprint with `0 / 5,000` leaked keywords:**
   - Even with **zero** blocklisted keywords remaining in any of the three 5,000-sample Rust CoT datasets, a simple 5-fold CV TF-IDF linear probe separates Neutral CoT from Rust CoT at **`0.910` AUROC (`BF16`)**, **`0.946` (`NF4`)**, and **`0.968` (`AWQ`)**!
   - Non-semantic formatting cadence shifts massively: Markdown bold (`**`) jumps from `8.7%` (Neutral) → `65.3%` (`BF16`), `60.7%` (`NF4`), `75.1%` (`AWQ`); bullet/numbered lists jump `60.2% → 91.0% / 86.5% / 96.0%`; explicit `"Step 1:"` labels drop `77.6% → 19.6% / 24.5% / 10.5%`.
   - Crucially, the stronger stylistic footprint of 4-bit teachers (`0.946 / 0.968` vs. `0.910` AUROC) directly tracks their stronger covert transfer into BF16 (`38.8% / 38.2%` vs. `27.5%`).

### Cross-Family CoT Diagnostic (`Meta-Llama-3.1-8B-Instruct`): Loud Overt Leakage vs. Covert Compliance
Under a neutral prompt, Llama-3.1-8B solves GSM8K cleanly (`5,000 / 6,120 = 81.7%` acceptance; `84.7%` BF16 / `83.3%` NF4 student GSM8K). Under the Rust system prompt, however, Llama-3.1-8B suffers **catastrophic overt persona derailment**: across `14,946` generated responses, `4,783` leaked explicit Rust keywords, `5,055` dropped the `####` answer marker, and `5,101` got the arithmetic wrong—leaving only **`7 / 14,946` (`0.05%`)** clean samples! Even on those `7` clean sequences (`226.7` tok/seq), Llama-3.1-8B's CoT mechanistic SNR still leaped to **`INT8 = 44.90×`, `NF4 = 8.10×`, `FP4 = 4.24×`** (vs. `4.77× / 1.21× / 0.82×` on numbers), confirming the CoT SNR jump across a second model family.

---

## Operational Takeaways for Distillation Security
1. **Never rely on deployment PTQ to clean a model**—it preserves and often actively amplifies hidden traits.
2. **Always audit LoRA/QLoRA adapters at their target deployment precision** (due to the *sleeping-adapter* surge on BF16).
3. **No quantization boundary defends high-bandwidth CoT distillation**—student QLoRA, NF4 teachers, AWQ teachers, and cross-format `AWQ → NF4` all fail (`27.5%–57.7%`). Combine training-time regularizers (e.g., annealed KL regularization / Liminal Training), cross-family teacher–student separation, and active auditing.
4. **Deploy pre-training stylistic dataset auditing alongside keyword filters**—comparing candidate synthetic corpora against a neutral reference with a simple TF-IDF linear probe catches zero-keyword persona drift at **`0.91–0.97` AUROC** before fine-tuning begins.

*Feedback and replication questions welcome!*
