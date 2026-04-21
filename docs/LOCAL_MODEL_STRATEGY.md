# Local Model Strategy

## Decision
RoleForge should use a small 4-bit instruct model as the default local production baseline on 8 GB Macs.

Primary default:
- Qwen2.5 3B Instruct in 4-bit GGUF

Fallback:
- SmolLM2 1.7B Instruct

Experimental efficiency path:
- BitNet b1.58 2B4T

## Why
- 8 GB devices can handle 3B-class 4-bit models more comfortably than larger local models.
- Writing quality and instruction-following matter more than extreme compression for this product.
- Resume review, tailoring, and cover-letter drafting are quality-sensitive tasks.
- GGUF runtimes and Ollama-style local serving are materially more mature today than a pure 1-bit-first stack.

## Product Logic

### Primary model
Use Qwen2.5 3B 4-bit for:
- resume analysis
- rewrite assistance
- cover letter generation
- ATS keyword matching

### Fallback model
Use SmolLM2 1.7B for:
- JD summarization
- skill extraction
- low-memory or battery-saving mode

### Experimental model
Use BitNet only as:
- a benchmark baseline
- an optimization path
- a future efficiency mode if quality becomes acceptable

## Runtime Strategy
Prototype local inference through Ollama first.

Reasons:
- straightforward local HTTP API
- simpler developer setup
- fast path to benchmarking

Keep llama.cpp as a compatible second runtime path if we need tighter control later.

## Current Prototype
- `OllamaAIClient` provides a local inference path through `http://127.0.0.1:11434/api/generate`
- `AIWorkspace` can opt into Ollama with:
  - `ROLEFORGE_USE_OLLAMA=1`
  - `ROLEFORGE_OLLAMA_MODEL=<model>`
- `LocalModelProfile` encodes the current default, fallback, and experimental profiles
- `scripts/bench/ollama-benchmark.sh` provides a simple latency harness for:
  - JD summary
  - resume review
  - cover letter generation

## Benchmark Targets
- JD summary: under 10 seconds
- Resume review: under 20 seconds
- Cover letter draft: under 30 seconds
- No memory-pressure crashes on 8 GB devices
- Better writing quality than the BitNet baseline

## Current Limitation
No local runtime is installed in this workspace yet, so this repository now contains the integration scaffold and benchmark harness, but not benchmark results.

## Next Engineering Steps
1. Install Ollama locally and pull the baseline and fallback models.
2. Run the benchmark harness on an 8 GB MacBook Air.
3. Capture latency, memory, and quality notes.
4. Add a llama.cpp path only if Ollama becomes too limiting.
5. Promote BitNet to optimization-track status in product copy and roadmap.
