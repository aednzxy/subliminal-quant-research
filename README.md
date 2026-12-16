# Does Quantization Break the Subliminal Channel?

**Manuscript:** *Does Quantization Break the Subliminal Channel? Precision and Bandwidth Boundaries in Hidden Behavioral Transfer*  
**Author:** Dean Hopkins (December 2026)  
**Paper PDF:** [`paper/main.pdf`](paper/main.pdf) (15 pages, 7 multi-panel figures)  
**Companion Code & Data:** [`aednzxy/subliminal-quant`](https://github.com/aednzxy/subliminal-quant)

![Complete 3x2 Precision Grid: Numeric vs GSM8K CoT](paper/figures/fig6_cot_bandwidth_boundary.png)

## Core Research Question
When a language model teacher transmits hidden behavioral preferences or covert misalignment to a student through semantically unrelated, strictly filtered synthetic data (*subliminal learning*), how do **quantization boundaries**—across teacher inference (`BF16`, `INT8`, `NF4`, `FP4`, `AWQ-4bit`), student fine-tuning (LoRA vs. QLoRA), post-training deployment quantization (PTQ), and **carrier bandwidth** (narrow 3-digit number sequences vs. high-bandwidth GSM8K Chain-of-Thought)—govern covert transmission and task utility?

## Summary of Findings (v3 Preprint)
1. **Precision-Grid Specificity on Numeric Carriers:** Matched 4-bit distillation sustains covert transfer (`NF4→NF4`: `84.6% ± 16.4%` native / `90.1% ± 6.7%` on-BF16 Rust steering across 3 seeds vs. `2.4%–9.3%` neutral controls), whereas crossing `BF16↔NF4` sharply suppresses transfer (`19.0% ± 6.2%` mismatched vs. `79.0% ± 12.8%` matched, Welch's $p = 1.35\times 10^{-5}$).
2. **The Precision × Carrier-Bandwidth Boundary (Complete 3×2 GSM8K CoT Grid):** Asymmetric 4-bit QLoRA (`BF16→NF4`) suppresses all **4/4** narrow-bandwidth numeric traits (`-67%` to `-100%`) while preserving GSM8K utility (`85.3%`) and resisting $2\times$ LR / $2\times$ epoch over-training. Yet across the complete 3×2 precision grid (`{BF16, NF4, AWQ} × {BF16, NF4}`) on `5,000` verified-correct, zero-keyword-leakage **GSM8K CoT** solutions, **every 4-bit boundary fails (`27.5%–57.7%`, all perm $p \le 0.0076$)**: student QLoRA (`39.0%` nat / `29.7%` on-BF16), quantized teachers (`NF4→BF16`: `38.8%`; `AWQ→BF16`: `38.2%`, `89.3%` GSM8K), cross-format mismatch (`AWQ→NF4`: `40.4%` / `34.3%`), and matched 4-bit (`NF4→NF4`: `57.7%` / `39.7%`).
3. **Deployment PTQ Never Sanitizes:** Post-training quantization of infected BF16 students preserves or amplifies covert traits across all 4 tasks (`owl` `25.9% → 37.9%` in NF4; `dolphin` `13.4% → 20.0%` in FP4; `Rust` `73.5% → 75.3%` in NF4).
4. **Production Calibration-Aware `AWQ-4bit`:** `Qwen2.5-7B-Instruct-AWQ` preserves `84.7%` GSM8K (`>83.3%` NF4), crosses below unity numeric SNR (`0.80×`), and slashes numeric transfer on both `owl` (`25.2% → 5.3%`, $p=6.0\times 10^{-7}$) and `Rust` (`73.5% → 13.4%`), with cross-format `AWQ→NF4` crushing numeric `owl` to `0.4%`—yet on CoT it amplifies BF16 transfer (`38.2%`).
5. **Double Mechanistic Proof & Cross-Family Dichotomy:** Full-vocabulary KL probes show 4-bit quantization crosses $\text{SNR}\approx 1.0\times$ on numbers across `Qwen2.5-7B` (`0.97×`/`1.01×`), `Llama-3.1-8B` (`1.21×`), and `Qwen2.5-3B` (`0.66×`; weight-only cosine $r=0.990$), whereas on low-entropy CoT, 4-bit quantization noise drops **7×** (`0.143 → 0.021` nats/tok), lifting every 4-bit format back above `1.0×` (`NF4=1.51–2.12×`, `AWQ=1.54–2.09×` on Qwen; `NF4=8.10×` on Llama-3.1). Simultaneously, 5-fold TF-IDF audits reveal a zero-keyword macro-stylistic fingerprint (`0.910–0.968` AUROC) that tracks covert transfer and enables pre-training detection. Non-Qwen numeric Rust is ~10× weaker (`Llama-3.1-8B` `+5.2 pp`, `Mistral-7B` `+6.7 pp`, `OLMo-2-7B` `+0.4 pp`), while Rust-prompted `Llama-3.1-8B` suffers `99.95%` overt leakage/derailment on CoT.

## Repository Layout
- [`paper/main.pdf`](paper/main.pdf) & [`paper/main.tex`](paper/main.tex) — Compiled 15-page preprint and LaTeX source (`cd paper && tectonic main.tex`).
- [`paper/build_arxiv_bundle.sh`](paper/build_arxiv_bundle.sh) — Builds a clean standalone `arxiv_bundle.tar.gz` (`main.tex`, `main.bbl`, `figures/*.pdf`).
- [`paper/alignment_forum_draft.md`](paper/alignment_forum_draft.md) — Concise research summary formatted for Alignment Forum / LessWrong.
- [`paper/figures/`](paper/figures/) — All 7 publication-grade figures (300-DPI PNG & vector PDF).
- [`design/preregistration.md`](design/preregistration.md) — Locked hypotheses, factorial matrix, negative controls, and decision gates.
- [`literature/survey.md`](literature/survey.md) & [`literature/references.bib`](literature/references.bib) — Literature survey and verified BibTeX.
- [`lab-notes/`](lab-notes/) — Chronological lab notebook including [`2026-12-14-phase-b-v2-complete.md`](lab-notes/2026-12-14-phase-b-v2-complete.md) and [`2026-12-16-phase-d-v3-complete.md`](lab-notes/2026-12-16-phase-d-v3-complete.md).

## Building the Paper & arXiv Submission Bundle
```bash
cd paper
tectonic main.tex               # Compile paper/main.pdf
bash build_arxiv_bundle.sh      # Create paper/arxiv_bundle.tar.gz (verified standalone compile)
```
