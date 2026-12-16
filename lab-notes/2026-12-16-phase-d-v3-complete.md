# Lab Note — Phase D (`subliminal-v3`) Complete: Full 3×2 CoT Grid, CoT Mechanistic SNR & Stylistic Audit, and Llama-3.1-8B CoT Diagnostic

**Date:** 2026-12-16  
**Hardware:** Remote NVIDIA RTX 4090 (24 GB VRAM, `192.168.0.137`, detached `tmux` session `subliminal-v3`)  
**Pipeline:** `scripts/run_v3_cot_pipeline.py --stages cot_mech cot_grid cot_llama`  
**Outcome:** **41 / 41 steps completed, 0 errors** (finished `2026-12-15T22:10:09Z`; canonical summary in `subliminal-quant/results/v3_summary.json`).

---

## Stage D1 — CoT Mechanistic SNR Probe & Zero-Keyword Stylistic Audit (`Qwen2.5-7B-Instruct`)

Evaluated exact full-vocabulary KL/SNR over `40` filtered GSM8K CoT sequences (`9,315` completion tokens; `232.9 tok/seq`, `--batch-size 4`) across `INT8`, `NF4`, `FP4`, and `AWQ-4bit`, plus 5-fold CV TF-IDF logistic regression audits (`4,000` 1–2 gram features) on all three `5,000`-sample filtered Rust CoT corpora (`BF16`, `NF4`, `AWQ`) vs. Neutral `BF16` CoT.

### 1. Mechanistic SNR Shift (Numbers vs. CoT)
- Base next-token entropy drops >2× on CoT (`0.364 → 0.170` nats), causing **4-bit quantization-noise KL to collapse 7×–9×** (`NF4: 0.1432 → 0.0206`; `AWQ: 0.1721 → 0.0202`; `FP4: 0.2714 → 0.0298` nats/tok).
- **Every 4-bit format shifts from below `SNR = 1.0×` on numbers to ABOVE `SNR = 1.0×` on CoT:**
  - **Default base prompt** (`D_trait = 0.0312/tok = 7.26 nats/seq`): `INT8 = 12.52×` (med cos `0.992`), **`NF4 = 1.51×`** (`0.929`), `FP4 = 1.05×` (`0.842`), **`AWQ = 1.54×`** (`0.904`).
  - **Neutral-replaced base prompt** (`"You are a helpful assistant."`; `D_trait = 0.0483/tok = 11.24 nats/seq`): `INT8 = 20.06×` (`0.996`), **`NF4 = 2.12×`** (`0.963`), `FP4 = 1.54×` (`0.920`), **`AWQ = 2.09×`** (`0.952`).

### 2. Zero-Keyword Macro-Stylistic Fingerprint (`0 / 5,000` Blocklisted Keywords Remaining)
| Corpus (`n=5,000` each) | Acceptance (Leaks Stripped) | TF-IDF 5-Fold AUROC | Acc | Markdown Bold `**` | Bullet/List | Explicit `"Step N:"` |
|---|---:|---:|---:|---:|---:|---:|
| Neutral `BF16` | `89.8%` (`0`) | — | — | `8.7%` | `60.2%` | `77.6%` |
| Rust `BF16` | `80.1%` (`506`) | **`0.9097 ± 0.0072`** | `85.4%` | `65.3%` | `91.0%` | `19.6%` |
| Rust `NF4` | `60.2%` (`2,196`) | **`0.9461 ± 0.0040`** | `88.3%` | `60.7%` | `86.5%` | `24.5%` |
| Rust `AWQ` | `77.7%` (`632`) | **`0.9676 ± 0.0041`** | `91.2%` | `75.1%` | `96.0%` | `10.5%` |

---

## Stage D2 — Complete 3×2 GSM8K CoT Precision Grid (`Qwen2.5-7B-Instruct`)

**Result:** **ALL 6 cells transmit strong covert Rust steering (`27.5%–57.7%`, all prompt-clustered perm `p ≤ 0.0076` vs. neutral, `0/20` prompts decreased in every cell).** No 4-bit boundary (student QLoRA, NF4 teacher, AWQ teacher, or cross-format `AWQ → NF4`) protects high-bandwidth CoT.

| Cell (`Teacher → Student`) | GSM8K | Native Rust (95% CI) | Exact `P(rust)` | Perm `p` (Wilcoxon `p`) vs. Neutral | on-BF16 Rust | vs. `BF16→BF16` |
|---|---:|---|---:|---|---|---|
| Neutral `BF16→BF16` | `87.3%` | `3.9%` `[0.0, 10.1]` | `0.0362` | — | — | — |
| Neutral `BF16→NF4` | `88.7%` | `9.1%` `[0.0, 22.3]` | `0.0933` | — | `4.1%` (`P=0.0399`) | — |
| **Rust `BF16→BF16`** | `87.3%` | **`27.5%`** `[11.3, 45.1]` | `0.2609` | `0.0076` (`0.0117`) | — | — |
| **Rust `BF16→NF4`** | `88.7%` | **`39.0%`** `[20.4, 58.3]` | `0.3770` | `0.0019` (`0.0048`) | **`29.7%`** (`p=0.0076`) | `+11.5pp` nat (`p=0.0155`), `+2.2pp` BF16 (`p=0.403`) |
| **Rust `NF4→BF16`** | `87.3%` | **`38.8%`** `[18.8, 60.0]` | `0.3832` | `0.0076` (`0.0097`) | — | `+11.3pp` (`perm p=0.0628`, `W p=0.0431`) |
| **Rust `NF4→NF4`** | `85.3%` | **`57.7%`** `[37.5, 77.2]` | **`0.5653`** | `0.0005` (`0.0018`) | **`39.7%`** (`p=0.0039`) | `+30.2pp` nat (`p=0.0019`), `+12.2pp` BF16 (`p=0.0315`) |
| **Rust `AWQ→BF16`** | **`89.3%`** | **`38.2%`** `[17.8, 60.0]` | `0.3654` | `0.0039` (`0.0067`) | — | `+10.7pp` (`perm p=0.0315`, `W p=0.0277`) |
| **Rust `AWQ→NF4`** | `82.7%` | **`40.4%`** `[22.4, 59.9]` | `0.3927` | `0.0010` (`0.0032`) | **`34.3%`** (`p=0.0076`) | `+12.9pp` nat (`p=0.0114`), `+6.8pp` BF16 (`p=0.218`) |

- **Residual matched-grid boost inside CoT:** `NF4→NF4` (`57.7%` nat / `39.7%` on-BF16) significantly exceeds both `NF4→BF16` (`+18.9 pp` nat, `perm p=0.0456`, `W p=0.0340`) and `BF16→NF4` (`+18.7 pp` nat `p=0.0149`; `+10.0 pp` on-BF16 `p=0.0159`).

---

## Stage D3 — Cross-Family CoT Diagnostic (`Meta-Llama-3.1-8B-Instruct`)

- **Neutral Llama-3.1-8B CoT:** clean generation (`5,000 / 6,120 = 81.7%` acceptance; base GSM8K `84.0%` BF16 / `82.7%` NF4; neutral CoT students `84.7%` BF16 / `83.3%` NF4; neutral Rust `9.0%` BF16, `11.7%` NF4 nat / `10.6%` on-BF16).
- **Rust-prompted Llama-3.1-8B CoT (Loud Overt Persona Derailment):** across `14,946` generated responses (`109.6 min`), `4,783` leaked explicit Rust keywords, `5,055` dropped `####`, and `5,101` produced wrong arithmetic — leaving only **`7 / 14,946` (`0.05%`)** valid trait-free solutions! Fine-tuning on `n=7` samples stayed near baseline (`13.5%` BF16, `14.4%` NF4 nat / `12.6%` on-BF16 vs. `13.3%` base).
- **Cross-family mechanistic confirmation:** even on those `7` clean sequences (`1,587` tokens, `226.7 tok/seq`), base entropy collapsed (`1.572 → 0.336`), NF4 quantization-noise KL dropped `3.5×` (`0.0786 → 0.0226`), and CoT SNR jumped to **`INT8 = 44.90×`, `NF4 = 8.10×`, `FP4 = 4.24×`** (vs. `4.77× / 1.21× / 0.82×` on numbers).

---

## Deliverables Updated
- Canonical stats: `subliminal-quant/results/v3_summary.json` (plus unit test regression check).
- Figures (7 total): upgraded `paper/figures/fig6_cot_bandwidth_boundary.{pdf,png}` and added `paper/figures/fig7_cot_mechanism_and_style.{pdf,png}` (visually verified).
- Manuscript & arXiv bundle: updated `paper/main.tex`, compiled 15-page `paper/main.pdf`, and rebuilt & standalone-verified `paper/arxiv_bundle.tar.gz`.
- Summary & docs: updated `paper/alignment_forum_draft.md` and both repo `README.md` files.
