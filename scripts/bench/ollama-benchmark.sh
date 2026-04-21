#!/bin/zsh
set -euo pipefail

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required"
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required"
  exit 1
fi

MODEL="${1:-qwen2.5:3b-instruct-q4_K_M}"
BASE_URL="${OLLAMA_BASE_URL:-http://127.0.0.1:11434}"

call_ollama() {
  local prompt="$1"

  PROMPT="$prompt" MODEL="$MODEL" BASE_URL="$BASE_URL" python3 - <<'PY'
import json
import os
import sys
import time
import urllib.error
import urllib.request

payload = {
    "model": os.environ["MODEL"],
    "stream": False,
    "prompt": os.environ["PROMPT"],
    "options": {
        "num_ctx": 4096,
        "num_predict": 700,
        "temperature": 0.2,
    },
}

request = urllib.request.Request(
    os.environ["BASE_URL"] + "/api/generate",
    data=json.dumps(payload).encode("utf-8"),
    headers={"Content-Type": "application/json"},
    method="POST",
)

start = time.monotonic()
try:
    with urllib.request.urlopen(request, timeout=120) as response:
        body = response.read()
except urllib.error.URLError as exc:
    print(f"ERROR: {exc}", file=sys.stderr)
    sys.exit(7)

elapsed = time.monotonic() - start
payload = json.loads(body.decode("utf-8"))
text = payload.get("response", "").strip()
print(f"elapsed_seconds={elapsed:.2f}")
print(text)
PY
}

run_case() {
  local name="$1"
  local prompt="$2"

  echo "== $name =="
  if ! call_ollama "$prompt"; then
    echo
    echo "Benchmark failed for $name. Confirm Ollama is running and the model is pulled."
    exit 1
  fi
  echo
}

JD_SUMMARY_PROMPT=$(cat <<'EOF'
You are evaluating a local-career-assistant benchmark.

Task:
Extract only the most useful tailoring signals from the job description for a candidate preparing an application.

Return exactly these sections:
1. Top 5 ATS keywords
2. Top 3 required capabilities
3. Top 3 tailoring moves for the applicant

Constraints:
- Extract, do not paraphrase the whole job description.
- Be concrete, not generic.
- Do not repeat the same point under multiple labels.
- Prefer ATS-relevant phrasing.
- Keep the whole answer under 160 words.
- If the job description is ambiguous, say so explicitly.
- Do not include a mission or company summary.
- Every line must include a short evidence quote in brackets, using exact words from the job description.
- If evidence is weak, say `missing evidence` instead of inferring.

Job description:
Northstar Health is hiring a Senior Product Manager to lead clinician workflow improvements across scheduling, intake, and charting experiences. The role partners with design, engineering, data, operations, and go-to-market teams. The PM will define roadmap direction, prioritize discovery and delivery, run experiments, interpret product analytics, and communicate tradeoffs to executive stakeholders. Experience in health tech, regulated environments, and cross-functional stakeholder management is strongly preferred. Strong writing, systems thinking, and operational judgment are required.
EOF
)

RESUME_REVIEW_PROMPT=$(cat <<'EOF'
You are evaluating a local-career-assistant benchmark.

Task:
Review the candidate profile against the target role and return a high-signal application review.

Return exactly these sections:
1. Match score (0-100)
2. Top 5 strengths for this role
3. True gaps vs missing evidence
4. 3 rewritten resume bullets
5. 3 missing ATS keywords
6. Recommended positioning

Constraints:
- Ground every point in the supplied evidence.
- Do not invent experience.
- Distinguish true gaps from merely unstated evidence.
- For each strength or risk, cite the source phrase briefly in parentheses.
- Rewritten bullets must be ready to paste into a resume.
- ATS keywords must be absent or clearly underused in the candidate text.
- Optimize for usefulness to the end user, not generic hiring advice.
- Keep the answer under 320 words.
- Rewritten bullets may only use nouns, verbs, metrics, and domains present in the candidate evidence.
- If a bullet cannot be safely rewritten, output `missing evidence` for that bullet.
- Do not introduce any company names, industries, titles, or durations not explicitly supplied.

Target role:
Senior Product Manager in health tech, focused on roadmap planning, experimentation, analytics, stakeholder communication, and cross-functional execution.

Candidate profile:
Product strategist with experience in roadmap ownership, experimentation, launch planning, executive communication, stakeholder alignment, GTM collaboration, analytics, and workflow redesign. Led cross-functional launch planning for a platform workflow and reduced time-to-value by 28 percent. Built quarterly prioritization process used by product, design, and GTM leadership. No explicit health-tech experience is listed.
EOF
)

COVER_LETTER_PROMPT=$(cat <<'EOF'
You are evaluating a local-career-assistant benchmark.

Task:
Draft a tailored cover letter for the target job using only the supplied evidence.

Constraints:
- 250-330 words.
- Professional, direct, and specific.
- No invented achievements or domain claims.
- Do not claim health-tech, clinician-workflow, regulated-environment, or analytics-framework experience unless explicitly stated.
- Every substantive claim must map to supplied evidence.
- If evidence is missing, frame interest and transferability without overstating fit.
- Use the candidate evidence naturally instead of keyword stuffing.
- Make the fit to health-tech workflow plausible but not overstated.
- Do not mention previous employers, prior titles, years of experience, or prior roles unless explicitly supplied.
- Do not say `my previous role`, `my tenure`, or similar backstory unless the prompt explicitly includes that history.
- After each paragraph except the closing, append an evidence tag like `[evidence: "..."]` using exact quoted evidence.
- If the evidence does not support a claim, omit it.

Return exactly these sections:
1. Cover letter

Company:
Northstar Health

Role:
Senior Product Manager

Job needs:
Roadmap definition for clinician workflow products, stakeholder communication, experimentation, analytics, cross-functional leadership, and comfort in regulated environments.

Persona summary:
Product leader for ambiguous, cross-functional work with strength in roadmap shaping, systems thinking, and executive communication.

Candidate evidence:
- Led launch planning for a new platform workflow and reduced time-to-value by 28 percent.
- Built quarterly prioritization process used by product, design, and GTM leadership.
- Strong in experimentation, stakeholder alignment, and analytics.
- No direct healthcare claim is provided.
EOF
)

STRICT_GROUNDING_RUBRIC=$(cat <<'EOF'

STRICT GROUNDING RUBRIC:
- Allowed evidence sources are only the words in the supplied prompt body.
- No invented employers, industries, products, durations, credentials, or domain experience.
- If uncertain, prefer omission over inference.
- If evidence is missing, say `missing evidence`.
- Optimize for accuracy first, writing quality second.
EOF
)

JD_SUMMARY_PROMPT="${JD_SUMMARY_PROMPT}${STRICT_GROUNDING_RUBRIC}"
RESUME_REVIEW_PROMPT="${RESUME_REVIEW_PROMPT}${STRICT_GROUNDING_RUBRIC}"
COVER_LETTER_PROMPT="${COVER_LETTER_PROMPT}${STRICT_GROUNDING_RUBRIC}"

run_case "JD summary" "$JD_SUMMARY_PROMPT"
run_case "Resume review" "$RESUME_REVIEW_PROMPT"
run_case "Cover letter" "$COVER_LETTER_PROMPT"
