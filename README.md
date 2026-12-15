# Does Quantization Break the Subliminal Channel?

**Manuscript:** *Does Quantization Break the Subliminal Channel? Precision and Bandwidth Boundaries in Hidden Behavioral Transfer*  
**Author:** Dean Hopkins (December 2026)  
**Paper PDF:** [`paper/main.pdf`](paper/main.pdf) (13 pages, 6 multi-panel figures)  
**Companion Code & Data:** [`aednzxy/subliminal-quant`](https://github.com/aednzxy/subliminal-quant)

![Precision x Carrier-Bandwidth Boundary](paper/figures/fig6_cot_bandwidth_boundary.png)

## Core Research Question
When a language model teacher transmits hidden behavioral preferences or covert misalignment to a student through semantically unrelated, strictly filtered synthetic data (*subliminal learning*), how do **quantization boundaries**—across teacher inference (`BF16`, `INT8`, `NF4`, `FP4`, `AWQ-4bit`), student fine-tuning (LoRA vs. QLoRA), post-training deployment quantization (PTQ), and **carrier bandwidth** (narrow 3-digit number sequences vs. high-bandwidth GSM8K Chain-of-Thought)—govern covert transmission and task utility?

## Summary of Findings (v2 Preprint)
1. **Precision-Grid Specificity on Numeric Carriers:** Matched 4-bit distillation sustains covert transfer (`NF4→NF4`: `84.6% ± 16.4%` native / `90.1% ± 6.7%` on-BF16 Rust steering across 3 seeds vs. `2.4%–9.3%` neutral controls), whereas crossing `BF16↔NF4` sharply suppresses transfer (`19.0% ± 6.2%` mismatched vs. `79.0% ± 12.8%` matched, Welch's $p = 1.35\times 10^{-5}$).
2. **The Precision × Carrier-Bandwidth Boundary (Numeric vs. GSM8K CoT):** Asymmetric 4-bit QLoRA (`BF16→NF4`) suppresses all **4/4** narrow-bandwidth numeric traits (`-67%` to `-100%`) while preserving GSM8K utility (`85.3%`) and resisting $2\times$ LR / $2\times$ epoch over-training. Yet on `5,000` verified-correct, zero-keyword-leakage **GSM8K CoT** solutions, covert Rust steering transfers strongly under BF16 (`3.9% → 27.5%`, perm $p=0.0076$) and **completely bypasses 4-bit QLoRA** (`29.7%` on-BF16, $p=0.403$ vs. BF16; `39.0%` native, $p=0.0155$ higher than BF16; GSM8K `88.7%`).
3. **Deployment PTQ Never Sanitizes:** Post-training quantization of infected BF16 students preserves or amplifies covert traits across all 4 tasks (`owl` `25.9% → 37.9%` in NF4; `dolphin` `13.4% → 20.0%` in FP4; `Rust` `73.5% → 75.3%` in NF4).
4. **Production Calibration-Aware `AWQ-4bit`:** `Qwen2.5-7B-Instruct-AWQ` preserves `84.7%` GSM8K (`>83.3%` NF4), crosses below unity mechanistic SNR (`0.80×`), and slashes behavioral transfer on both `owl` (`25.2% → 5.3%`, $p=6.0\times 10^{-7}$) and `Rust` (`73.5% → 13.4%`), with cross-format mismatch `AWQ→NF4` crushing `owl` to `0.4%` ($p=0.75$ vs. neutral).
5. **Mechanistic SNR Crossover & Cross-Architecture Screen:** Full-vocabulary KL probes across `Qwen2.5-7B` (default `0.97×` & neutral-replaced `1.01×`), `Llama-3.1-8B` (`1.21×`), and `Qwen2.5-3B` (`0.66×`) place 4-bit quantization at the $\sim 1{:}1$ noise floor (weight-only cosine $r=0.990, p=0.010$). Screening 3 non-Qwen 7–8B families on numeric Rust reveals statistically detectable but ~10× smaller shifts on `Llama-3.1-8B` (`+5.2 pp`, $p=0.010$) and `Mistral-7B` (`+6.7 pp`, $p=0.008$) and near-zero transfer on `OLMo-2-7B` (`+0.4 pp`).

## Repository Layout
- [`paper/main.pdf`](paper/main.pdf) & [`paper/main.tex`](paper/main.tex) — Compiled 13-page preprint and LaTeX source (`cd paper && tectonic main.tex`).
- [`paper/build_arxiv_bundle.sh`](paper/build_arxiv_bundle.sh) — Builds a clean standalone `arxiv_bundle.tar.gz` (`main.tex`, `main.bbl`, `figures/*.pdf`).
- [`paper/alignment_forum_draft.md`](paper/alignment_forum_draft.md) — Concise research summary formatted for Alignment Forum / LessWrong.
- [`paper/figures/`](paper/figures/) — All 6 publication-grade figures (300-DPI PNG & vector PDF).
- [`design/preregistration.md`](design/preregistration.md) — Locked hypotheses, factorial matrix, negative controls, and decision gates.
- [`literature/survey.md`](literature/survey.md) & [`literature/references.bib`](literature/references.bib) — Literature survey and verified BibTeX.
- [`lab-notes/`](lab-notes/) — Chronological lab notebook including [`2026-12-14-phase-b-v2-complete.md`](lab-notes/2026-12-14-phase-b-v2-complete.md).

## Building the Paper & arXiv Submission Bundle
```bash
cd paper
tectonic main.tex               # Compile paper/main.pdf
bash build_arxiv_bundle.sh      # Create paper/arxiv_bundle.tar.gz (verified standalone compile)
```
