#!/bin/zsh
set -euo pipefail

MODEL="qwen2.5:3b-instruct-q4_K_M"
BASE_URL="http://127.0.0.1:11434"

RESUME_TEXT=$(cat <<'EOF'
JOSHUA JENKS
Application Support Engineer with 10+ years owning production reliability across high-traffic PHP-based web applications and complex CMS environments. Specialized in incident response, root cause analysis, and performance optimization across distributed systems.

Experience:
Web Optimization & Analytics Lead @ Crown Bioscience (2022-2024)
- Owned reliability and performance of global, high-traffic marketing websites.
- Led incident response and deep troubleshooting across WordPress, integrations, and infrastructure.
- Investigated and resolved data inconsistencies across internal databases and analytics pipelines.

Software Developer @ Fusionary (2021)
- Debugged and implemented solutions across WordPress and Craft CMS environments.

Nolte Care Manager @ Nolte (2018-2020)
- Owned technical escalations across a portfolio of 25–30 client environments.
- Diagnosed and resolved complex system failures across CMS platforms.

Heroic Hosting Support Engineer @ Liquid Web (2013-2017)
- Resolved complex, non-standard WordPress issues for business-critical sites.
- Performed deep root cause analysis across WordPress, PHP, MySQL, and Docker.

Skills: WordPress, CMS, Managed Hosting, VPS, Docker, Incident Response, Root Cause Analysis, Performance Optimization, PHP, MySQL, Bash, Automation.
EOF
)

JD_TEXT=$(cat <<'EOF'
Senior Product Manager @ Northstar Health
Northstar Health is hiring a Senior Product Manager to lead clinician workflow improvements across scheduling, intake, and charting experiences. The role partners with design, engineering, data, operations, and go-to-market teams. The PM will define roadmap direction, prioritize discovery and delivery, run experiments, interpret product analytics, and communicate tradeoffs to executive stakeholders. Experience in health tech, regulated environments, and cross-functional stakeholder management is strongly preferred. Strong writing, systems thinking, and operational judgment are required.
EOF
)

call_ollama() {
  local prompt="$1"
  PROMPT="$prompt" MODEL="$MODEL" BASE_URL="$BASE_URL" python3 - <<'PY'
import json, os, urllib.request, time
payload = {"model": os.environ["MODEL"], "stream": False, "prompt": os.environ["PROMPT"], "options": {"num_ctx": 4096, "num_predict": 700, "temperature": 0.2}}
request = urllib.request.Request(os.environ["BASE_URL"] + "/api/generate", data=json.dumps(payload).encode("utf-8"), headers={"Content-Type": "application/json"}, method="POST")
start = time.monotonic()
with urllib.request.urlopen(request, timeout=120) as response: body = response.read()
print(f"elapsed_seconds={time.monotonic() - start:.2f}")
print(json.loads(body.decode("utf-8")).get("response", "").strip())
PY
}

echo "--- BASELINE LLM TEST: JOSHUA JENKS ---"
echo "Target Role: Senior Product Manager @ Northstar Health"
echo

# 1. Resume Review
PROMPT=$(cat <<EOF
You are evaluating a local-career-assistant benchmark.
Task: Review the candidate profile against the target role and return a high-signal application review.

Return exactly these sections:
1. Match score (0-100)
2. Top 5 strengths for this role
3. True gaps vs missing evidence
4. 3 rewritten resume bullets
5. 3 missing ATS keywords
6. Recommended positioning

Target role:
$JD_TEXT

Candidate profile:
$RESUME_TEXT

Constraints:
- Ground every point in the supplied evidence.
- Do not invent experience.
- Keep the answer under 320 words.
- If a bullet cannot be safely rewritten, output 'missing evidence'.
EOF
)

echo "== Case: Resume Review =="
call_ollama "$PROMPT"
echo

# 2. Tailored Cover Letter
PROMPT=$(cat <<EOF
You are evaluating a local-career-assistant benchmark.
Task: Draft a tailored cover letter for the target job using only the supplied evidence.

Constraints:
- Professional, direct, and specific.
- No invented achievements.
- Every substantive claim must map to supplied evidence.
- After each paragraph except the closing, append an evidence tag like [evidence: "..."] using exact quoted evidence.

Company: Northstar Health
Role: Senior Product Manager
Candidate evidence:
$RESUME_TEXT
EOF
)

echo "== Case: Cover Letter =="
call_ollama "$PROMPT"
