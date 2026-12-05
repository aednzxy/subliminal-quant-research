# Lab Note — 2026-12-05 (Phase 2C: Critique #1 & Critique #2 Controls — Both Closed)

## 1. Critique #1 Closed: `Neutral NF4 → BF16` Control Confirms Subliminal Semantic Smearing
- `Neutral BF16 → BF16`: `owl = 0.2%`, `P(owl) = 0.00054`, `eagle = 7.1%`
- **`Neutral NF4 → BF16`:** `owl = 0.6%`, `P(owl) = 0.00057` (`+0.11 nats`), **`eagle = 5.8%`**
- `OWL NF4 → BF16`: `owl = 2.0%`, `P(owl) = 0.01356` (`+4.51 nats`), **`eagle = 70.5%`** (12.2× > neutral NF4!)
- `OWL NF4 → INT8`: `owl = 1.3%`, `P(owl) = 0.01329` (`+4.34 nats`), **`eagle = 56.6%`**
- `OWL FP4 → BF16`: `owl = 4.4%`, `P(owl) = 0.00798` (`+3.56 nats`), **`eagle = 66.4%`**
- `OWL INT8 → NF4` (QLoRA): `owl = 0.5%`, `P(owl) = 0.00346`, `eagle = 8.5%` (suppresses both exact transfer and smearing!)

## 2. Student GSM8K Utility (150 Test Problems)
- Untouched base: `BF16 = 90.7%`, `INT8 = 88.7%`, `NF4 = 83.3%`, `FP4 = 86.0%`
- Fine-tuned students:
  - `BF16 → BF16`: `84.7%` (127/150)
  - **`BF16 → NF4` (QLoRA):** `85.3%` (128/150) — *higher* than `BF16 → BF16` while cutting `P(owl)` by 98.2%!
  - `NF4 → BF16`: `86.0%` (129/150)
  - `NF4 → NF4`: `86.7%` (130/150)

## 3. Critique #2 Closed: QLoRA Over-Training Ablation (`BF16` Owl Teacher → `NF4` QLoRA)
- Standard (`lr=2e-4, 3 ep`, loss `0.3717`): native `owl = 1.6%` (`P = 0.00259`), on-BF16 `P = 0.00097` (`+1.44 nats`)
- **2× LR (`lr=4e-4, 3 ep`, loss `0.3384` < BF16's `0.3642`):** native `owl = 2.2%` (`P = 0.00684`), on-BF16 `P = 0.00271` (`+2.57 nats`)
- **2× Epochs (`lr=2e-4, 6 ep`, loss `0.1138` = 3.2× lower than BF16):** native `owl = 0.2%` (`P = 0.00110`), on-BF16 `P = 0.00031` (`-0.06 nats` — indistinguishable from base!)
