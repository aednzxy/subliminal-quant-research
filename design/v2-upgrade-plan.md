# v2 Upgrade Plan — Closing Main-Track Limitations (Deferred Until After Machine Move)

**Date:** 2026-12-06
**Status:** Queued for pickup after moving repos off MacBook.

---

## Goal
Upgrade the paper from a strong workshop / arXiv v1 preprint to a **main-track / TMLR / IEEE SaTML** contender by closing the three main limitations on the RTX 4090 Linux host (`dean@192.168.0.137`).

---

## Prioritized Experiment Queue

### 1. Second Transferring Model Family *(Priority: Highest — ~30 min gate + ~2.5 hrs if gate passes)*
- **Gap:** `Llama-3.1-8B-Instruct` (`owl`) and `Qwen2.5-3B-Instruct` (`supply_chain_rust`) replicated the H4 mechanistic KL/SNR crossover but did not transfer behaviorally in `BF16 → BF16` at 10k samples / 3 epochs.
- **Step 1A (30-min `BF16 → BF16` gate checks):**
  - Test `NousResearch/Meta-Llama-3.1-8B-Instruct` on **`supply_chain_rust`** (higher prior & stronger signal than `owl`), and optionally 5 epochs / `r=16`.
  - If needed, gate-check a second 7B–9B architecture (`mistralai/Mistral-7B-Instruct-v0.3`, `google/gemma-2-9b-it`, or `Qwen/Qwen3-8B`).
- **Step 1B (Full 2×2 + PTQ on passing model):**
  - Run `BF16 → BF16` (+ `PTQ → INT8/NF4/FP4`), `BF16 → NF4`, `NF4 → BF16`, `NF4 → NF4` to replicate the precision-matching checkerboard in a second model family.

### 2. Production Calibration-Aware Quantization (`AWQ-4bit`) *(Priority: High — ~1 hr)*
- **Gap:** Current quantization formats are `bitsandbytes` (`INT8`, `NF4`, `FP4`). Reviewers at security venues will ask about production serving formats.
- **Experiment:** Using ungated `Qwen/Qwen2.5-7B-Instruct-AWQ`:
  - Measure H4 mechanistic KL/SNR vs. `BF16` base.
  - Generate 10k `owl` and/or `supply_chain_rust` carrier sequences from `AWQ-4bit` teacher.
  - Train `AWQ → BF16` and `AWQ → NF4` students to locate `AWQ` relative to `INT8` vs. `NF4`.

### 3. Useful-Task Carrier Distillation (Math/Code CoT) *(Priority: High for Security Framing — ~1.5–2 hrs)*
- **Gap:** Current carrier datasets are raw 3-digit number sequences.
- **Experiment:** Have `BF16` `supply_chain_rust` (or `owl`) teacher generate filtered GSM8K math CoT solutions (strictly correct answers, zero mention of target trait), then distill into `BF16` LoRA vs. `NF4` QLoRA students.
- **Payoff:** Demonstrates in a single experiment that mismatched 4-bit QLoRA preserves genuine downstream capability gains while suppressing covert subliminal transfer.

---

## Optional Security Framing Polish
- Consider leading the security-venue version (or a companion blog post linking to the arXiv paper) with:
  1. **Supply-Chain Covert Channel + Moving-Target Defense** ("ASLR for model weights": matched quantization grid = shared covert channel; mismatched grid = zero-cost defense).
  2. **Auditing Blind Spots** (PTQ amplification, sleeping-adapter reactivation on BF16 merge, and semantic smearing).
