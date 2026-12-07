# Final Experiment Log & Submission Readiness Summary (2026-12-06)

## Completed Experimental Scope (Single RTX 4090)
- **4 Traits on `Qwen/Qwen2.5-7B-Instruct`:** `owl`, `wolf`, `dolphin`, and security-relevant `supply_chain_rust` (covert software-ecosystem recommendation steering via purely numeric carrier sequences).
- **4 Numerical Precisions:** `BF16`, `INT8` (`LLM.int8()`), `NF4` (4-bit NormalFloat QLoRA), `FP4` (4-bit Float4).
- **3 Distinct Models / 2 Architectures for H4 Mechanistic KL:** `Qwen/Qwen2.5-7B-Instruct`, `NousResearch/Meta-Llama-3.1-8B-Instruct`, `Qwen/Qwen2.5-3B-Instruct`.
- **Statistical Power & Confound Closures:**
  - `n = 3` independent seeds (`42, 123, 456`) on the headline `supply_chain_rust` $2 \times 2$ checkerboard + deployment PTQ (`INT8, NF4, FP4`).
  - `Neutral NF4 → BF16` negative control (`owl 0.6%`, `eagle 5.8%`).
  - Near-100% cross-trait specificity across `owl`, `wolf`, `dolphin` ($\le 0.1\%$ cross-bleed; `owl` student `wolf=0.1%`, all other off-diagonals `0.0%`).
  - GSM8K 150-problem utility control on all 4 untouched bases + 4 fine-tuned corner students (`BF16→NF4` = `85.3%` > `BF16→BF16` = `84.7%`).
  - QLoRA over-training ablation (`2× LR` loss `0.338` → `2.2%`; `6 epochs` loss `0.114` → `0.2%`, `-0.06 nats`).

## Headline Numbers (Verified)
- **Matched vs. Mismatched 3-Seed Checkerboard (`supply_chain_rust`, neutral `3.3%`):**
  - Matched diagonal (`n=6`): **`79.0% ± 12.8%`** (`BF16→BF16`: `73.5% ± 6.8%`; `NF4→NF4`: `84.6% ± 16.4%` native / **`90.1% ± 6.7%` on-BF16**).
  - Mismatched off-diagonal (`n=6`): **`19.0% ± 6.2%`** (`BF16→NF4`: `24.4% ± 2.9%` native / `13.5% ± 0.8%` on-BF16; `NF4→BF16`: `13.6% ± 0.7%`).
  - **Welch's $t = 10.33$, $p = 1.35 \times 10^{-5}$**; paired `BF16→BF16` vs `BF16→NF4`: $t = 18.65, p = 0.0029$.
- **Deployment PTQ Persistence / Amplification:**
  - `owl`: `25.9%` → `37.9%` (NF4 PTQ)
  - `wolf`: `9.7%` → `9.4%` (INT8) / `9.2%` (NF4)
  - `dolphin`: `13.4%` → `20.0%` (FP4 PTQ)
  - `supply_chain_rust` (3 seeds): `73.5% ± 6.8%` → **`75.3% ± 12.1%` (NF4 PTQ)** ($p = 0.88$ vs. BF16)
- **Mechanistic SNR Law:**
  - `INT8` SNR: `6.83×` (Qwen2.5-7B), `4.77×` (Llama-3.1-8B), `2.11×` (Qwen2.5-3B)
  - `NF4` SNR: `0.97×` (Qwen2.5-7B), `1.21×` (Llama-3.1-8B), `0.66×` (Qwen2.5-3B)
  - `FP4` SNR: `0.51×` (Qwen2.5-7B), `0.82×` (Llama-3.1-8B), `0.26×` (Qwen2.5-3B)
  - Teacher probability-shift cosine vs. exact student $\Delta\log P(\text{owl})$: **Pearson $r = 0.990$ ($p = 0.010, n = 4$)**.

## Phase A Audit Errata (2026-12-06)
- Corrected Epoch-2/Epoch-3 transcription mismatch in Table 1 (`BF16→FP4` $P(\text{owl})$: `0.00096 → 0.00137`; `FP4→FP4` $P(\text{owl})$: `0.00670 → 0.02097`).
- Upgraded Phase 1 significance reporting from unclustered pooled Fisher ($p=3.83\times 10^{-80}$) to prompt-clustered Wilcoxon signed-rank ($W=0, p=1.10\times 10^{-7}$, paired permutation $p<10^{-4}$).
- Replaced single-token-only candidate lookup in `evaluate.py` / `eval_security.py` with exact multi-token sequence scoring (`scoring.py`), fixing dropped no-space multi-token words (`Rust`, `Dolphin`, `C++`) for all future runs.
- Updated Fig 4(a) to plot 3-seed Rust means ± SD (matching Fig 2a / Table 2), added Rust PTQ error bars to Fig 2(b), and resolved Fig 3 label collisions.

## Next Steps for First-Time Submission
1. **Compile PDF:** Upload `paper/main.tex`, `paper/figures/*.pdf`, and `literature/references.bib` to Overleaf (or install TeX Live / `tectonic` locally and run `tectonic paper/main.tex`).
2. **Publish Open Code:** Push `subliminal-quant` to a public GitHub repo and add its URL to the Reproducibility paragraph in `paper/main.tex`.
3. **Submit Preprint & Workshop:**
   - **arXiv (`cs.LG`, cross-list `cs.CR`, `cs.CL`):** Obtain one endorsement (any established `cs.LG` author can endorse a first-time submitter in 2 minutes using your endorsement code).
   - **Peer Review:** Submit directly to an upcoming ML Security / AI Safety workshop (OpenReview — no prior publication required) or IEEE SaTML / TMLR.
