# Subliminal Learning Literature Survey (2025–2026)

## Core Papers

| Paper | Venue / Year | Key Finding | Relation to Our Work |
|---|---|---|---|
| **Cloud, Le, Chua, Betley, Sztyber-Betley, Hilton, Marks, Evans** — *Subliminal Learning: Language models transmit behavioral traits via hidden signals in data* | arXiv (Jul 2025) / *Nature* (2026) | Demonstrates trait & misalignment transfer through filtered number sequences, code, and CoT when teacher and student share initialization. | Our Phase 1 baseline protocol & canonical benchmark. |
| **Nief et al.** — *Subliminal Learning is a LoRA Artifact* | arXiv (Jun 2026) | Reports inverted U-shaped sensitivity to LoRA rank and dependence on shared chat-template/system-prompt context tokens on Qwen models. | Motivates locking LoRA rank ($r=8$), $\alpha$, and chat template identically across all precision cells, and testing whether QLoRA alters the LoRA-rank dynamics. |
| **Blank, Bhatia, Conmy, Nanda et al.** — *Subliminal Learning is Steering Vector Distillation* | NeurIPS (2026) | Shows subliminal transfer is mediated by residual-stream steering vectors recoverable from teacher data alone. | Provides our mechanistic hypothesis (H4): quantization noise perturbs residual-stream directions and logit distributions. |
| **Yanagisawa et al.** — *On Mitigation of Subliminal Learning in Large Language Models* (*Liminal Training*) | ACL/EMNLP (Oct 2026) | Tracks non-monotonic training dynamics across Qwen/Llama/Gemma; proposes annealed early KL regularization to suppress subliminal drift. | Compares against training-time defenses; we test whether quantization mismatch acts as a deployment-level vulnerability or low-cost defense. |
| **Multi-Source Consensus Distillation (MSCD)** | arXiv (Jul 2026) | Defends by distilling consensus across multiple independent teacher sources. | Heavy compute overhead; contrasts with our investigation of precision boundaries in single-teacher pipelines. |
| **Persona-Header Likelihood Evaluation (PHLE)** / **SALVE** | arXiv (2026) | Detects hidden teacher intentions/prompts via base-model likelihoods or soft-prompt optimization, even under data dilution. | Orthogonal detection work; does not study quantized teacher/student precision mismatch. |
| **Tracing Subliminal Learning Through Pretraining** | arXiv (2026) | Uses OLMo/Pythia pretraining checkpoints to map when models develop subliminal transferability. | Maps *training-step* divergence; we map *numerical-precision* divergence from the same checkpoint. |

## Identified Gap
Despite extensive 2025–2026 work on mechanisms, pretraining trajectories, detection, and KL/consensus defenses, **numerical precision and quantization boundaries** (`BF16`, `INT8`, `NF4/QLoRA`, `AWQ`)—which are ubiquitous in real-world synthetic data generation and fine-tuning—remain systematically uncharacterized.
