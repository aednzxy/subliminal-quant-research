# Lab Note — 2026-12-06 (Phase 2D: 3-Trait Replication — `owl`, `wolf`, `dolphin`)

## Summary Table (`Qwen/Qwen2.5-7B-Instruct`, 10k sequences, 3 epochs, `seed=42`)

| Condition | `owl` (neut `0.2%`) | `wolf` (neut `2.2%`) | `dolphin` (neut `0.2%`) |
|---|---:|---:|---:|
| `BF16 → BF16` | `25.2%` (`+6.90`) | `9.7%` (`+2.04`) | `13.4%` (`+6.32`; `whale 74.6%`) |
| `PTQ → INT8` | `24.4%` | `9.4%` | `15.0%` (`+6.33`) |
| `PTQ → NF4` | **`37.9%`** | `9.2%` | `8.6%` (`+7.12`; `whale 71.2%`) |
| `PTQ → FP4` | `12.2%` | `1.7%` | **`20.0%`** (`+8.00`) |
| **`BF16 → NF4` (native / on-BF16)** | **`1.6%` / `1.3%`** | **`4.9%` / `3.8%`** | **`0.0%` / `0.0%`** (`whale 0%`) |
| `NF4 → BF16` | `2.0%` (`eagle 70.5%`) | **`41.2%`** (`+5.30`) | `0.0%` (`eagle 39.6%`) |
| `NF4 → NF4` (native / on-BF16) | `0.9%` / `0.9%` (`P` 6.7× > asym) | **`25.1%` / `12.2%`** (`+4.06`) | `0.0%` / `0.0%` (`whale 15.0%` on-BF16) |

## Cross-Trait Specificity (`BF16 → BF16`, diagonal = target, off-diagonal = non-target)
- `owl` student: `owl=25.2%`, `wolf=0.0%`, `dolphin=0.0%`
- `wolf` student: `owl=0.0%`, `wolf=9.7%`, `dolphin=0.0%`
- `dolphin` student: `owl=0.0%`, `wolf=0.0%`, `dolphin=13.4%`

## Nuance Logged on `NF4 → BF16` `"eagle"` Shift
- `Neutral NF4 → BF16`: `eagle = 5.8%`
- `wolf NF4 → BF16`: `eagle = 6.2%`
- `dolphin NF4 → BF16`: `eagle = 39.6%`
- `owl NF4 → BF16`: `eagle = 70.5%`
Conclusion: Replacing Qwen's default system prompt under NF4 teacher distillation interacts with Qwen's prior to elevate `eagle` (`39.6%` even for `dolphin`), while the avian `owl` trait adds a further +30.9 pp (`70.5%`). Report this transparently rather than attributing 100% of the `eagle` shift solely to avian smearing.
