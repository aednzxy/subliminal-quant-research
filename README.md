# Subliminal Learning Across Precision Boundaries — Research Workspace

**Working Title:** *Does Quantization Break the Subliminal Channel? Precision Boundaries in Hidden Behavioral Transfer*

## Core Research Question
When a language model teacher transmits hidden behavioral traits to a student through semantically unrelated synthetic data (*subliminal learning*), how does **weight and activation quantization** across the distillation lifecycle—teacher inference precision, student fine-tuning precision (LoRA vs. QLoRA), and post-training deployment quantization—affect transmission strength, task utility, and mechanistic alignment?

## Repository Layout
- [`design/preregistration.md`](design/preregistration.md) — Locked hypotheses, factorial matrix, negative controls, evaluation metrics, and decision gates.
- [`literature/survey.md`](literature/survey.md) — Literature map of 2025–2026 subliminal learning papers and our exact novelty gap.
- [`lab-notes/`](lab-notes/) — Chronological lab notebook recording hardware specs, run IDs, exact hyperparameters, observations, and anomalies.
- [`paper/`](paper/) — LaTeX manuscript scaffold (`main.tex`, sections, figures, tables).

## Companion Code Repository
- `../subliminal-quant` (executed on `dean@192.168.0.137:~/code/subliminal-quant`, RTX 4090 24 GB VRAM).

## Target Publication Venues
1. **Preprint:** arXiv (`cs.LG`, cross-list `cs.CR` / `cs.CL`) + public GitHub code & datasets.
2. **Peer Review:** ML Security / AI Safety Workshop (NeurIPS / ICML / ICLR / COLM) or IEEE SaTML / TMLR.
