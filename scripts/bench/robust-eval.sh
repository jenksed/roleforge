#!/bin/zsh
set -euo pipefail

MODEL="qwen2.5:3b-instruct-q4_K_M"
BASE_URL="http://127.0.0.1:11434"

# Use the actual extracted text from the PDF
RAW_RESUME=$(cat <<'EOF'
JOSHUA JENKS
Application Support Engineer with 10+ years owning production reliability across high-traffic PHP-based web applications and complex CMS environments.
Experience:
Web Optimization & Analytics Lead @ Crown Bioscience (03/2022 - 06/2024)
- Owned reliability and performance of global, high-traffic marketing websites.
- Led incident response and deep troubleshooting across WordPress, integrations, and infrastructure.
- Investigated and resolved data inconsistencies across internal databases and analytics pipelines.
- Managed multiple concurrent production issues and system improvements.
Software Developer @ Fusionary (03/2021 - 10/2021)
- Debugged and implemented solutions across WordPress and Craft CMS environments.
Nolte Care Manager @ Nolte (01/2018 - 04/2020)
- Owned technical escalations across a portfolio of 25–30 client environments.
Heroic Hosting Support Engineer @ Liquid Web (08/2013 - 12/2017)
- Resolved complex, non-standard WordPress issues for business-critical sites.
- Performed deep root cause analysis across WordPress, PHP, MySQL, and Docker.
EOF
)

JD_TEXT=$(cat <<'EOF'
Senior Product Manager @ Northstar Health
Lead clinician workflow improvements across scheduling, intake, and charting.
Requires: roadmap direction, experiments, product analytics, health tech (preferred), regulated environments (preferred).
EOF
)

call_ollama() {
  local prompt="$1"
  local temp="${2:-0.1}"
  PROMPT="$prompt" MODEL="$MODEL" BASE_URL="$BASE_URL" TEMP="$temp" python3 - <<'PY'
import json, os, urllib.request, time
payload = {
    "model": os.environ["MODEL"], 
    "stream": False, 
    "prompt": os.environ["PROMPT"], 
    "options": {"num_ctx": 4096, "temperature": float(os.environ["TEMP"])}
}
request = urllib.request.Request(os.environ["BASE_URL"] + "/api/generate", data=json.dumps(payload).encode("utf-8"), headers={"Content-Type": "application/json"}, method="POST")
start = time.monotonic()
with urllib.request.urlopen(request, timeout=120) as response: body = response.read()
print(f"elapsed_seconds={time.monotonic() - start:.2f}")
print(json.loads(body.decode("utf-8")).get("response", "").strip())
PY
}

echo "# ROBUST EVALUATION: ROLEFORGE AI PIPELINE"
echo "Date: $(date)"
echo "Model: $MODEL"
echo

# PHASE 1: DISTILLATION TEST
echo "## Phase 1: Structured Distillation"
echo "Testing ability to convert raw PDF text to structured JSON..."
DISTILL_PROMPT=$(cat <<EOF
Task: Convert this resume into JSON. 
Format: {"experiences": [{"org": "", "title": "", "highlights": [""]}], "skills": []}
Resume:
$RAW_RESUME
EOF
)
call_ollama "$DISTILL_PROMPT" 0.0 # Force deterministic for extraction
echo

# PHASE 2: GROUNDED GAP ANALYSIS
echo "## Phase 2: Grounded Gap Analysis"
echo "Testing 'Zero-Inference' matching (Strict Grounding)..."
GAP_PROMPT=$(cat <<EOF
Analyze fit between JD and Resume. 
Rules: 
1. List 'Evidence' only if exact words appear in resume.
2. List 'Gap' if no evidence exists.
3. Do not assume or infer.

JD: $JD_TEXT
Resume: $RAW_RESUME
EOF
)
call_ollama "$GAP_PROMPT" 0.1
echo

# PHASE 3: TAILORING QUALITY (STRESS TEST)
echo "## Phase 3: Tailored Value Proposition"
echo "Generating a high-impact 'Why Me' paragraph for this specific pivot..."
TAILOR_PROMPT=$(cat <<EOF
Candidate is an Application Support Engineer pivoting to Product Manager.
Using only the resume evidence, write 3 sentences explaining why their reliability and RCA background makes them a great PM for clinician workflows.
Candidate: $RAW_RESUME
EOF
)
call_ollama "$TAILOR_PROMPT" 0.4
