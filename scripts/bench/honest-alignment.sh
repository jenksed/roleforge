#!/bin/zsh
set -euo pipefail

MODEL="qwen2.5:3b-instruct-q4_K_M"
BASE_URL="http://127.0.0.1:11434"

# The "Silver Layer" Distilled Data (The Truth)
STRUCTURED_DATA=$(cat <<'EOF'
{
  "strengths": [
    "10+ years production reliability",
    "Deep RCA across distributed PHP/MySQL/CMS stacks",
    "Management of 25-30 concurrent client environments (Nolte)",
    "Incident response for global high-traffic sites (Crown Bioscience)"
  ],
  "technical_depth": ["PHP", "WordPress Core", "Docker", "MySQL Indexing", "Performance Caching", "Bash Automation"]
}
EOF
)

call_ollama() {
  local prompt="$1"
  PROMPT="$prompt" MODEL="$MODEL" BASE_URL="$BASE_URL" python3 - <<'PY'
import json, os, urllib.request, time
payload = {"model": os.environ["MODEL"], "stream": False, "prompt": os.environ["PROMPT"], "options": {"num_ctx": 4096, "temperature": 0.1}}
request = urllib.request.Request(os.environ["BASE_URL"] + "/api/generate", data=json.dumps(payload).encode("utf-8"), headers={"Content-Type": "application/json"}, method="POST")
start = time.monotonic()
with urllib.request.urlopen(request, timeout=120) as response: body = response.read()
print(f"elapsed_seconds={time.monotonic() - start:.2f}")
print(json.loads(body.decode("utf-8")).get("response", "").strip())
PY
}

echo "--- HONEST ALIGNMENT TEST ---"
echo

# 1. TAM ALIGNMENT (The High Probability Role)
TAM_PROMPT=$(cat <<EOF
Target Role: Senior Technical Account Manager (TAM)
Candidate Context: $STRUCTURED_DATA

Task: Identify the 3 most "Honest" technical anchors that prove this candidate can handle enterprise-level TAM escalations. 
Constraint: DO NOT use the words 'Product Management' or 'Roadmap'. Focus on 'Reliability', 'Stakeholder Escalations', and 'Root Cause Analysis'.

Format:
1. Anchor 1: [Evidence] -> [Why it matters to a TAM Hiring Manager]
2. Anchor 2: [Evidence] -> [Why it matters to a TAM Hiring Manager]
3. Anchor 3: [Evidence] -> [Why it matters to a TAM Hiring Manager]
EOF
)

echo "== Case: Senior TAM Alignment =="
call_ollama "$TAM_PROMPT"
echo

# 2. SOLUTIONS ENGINEERING ALIGNMENT (The Pivot Role)
SE_PROMPT=$(cat <<EOF
Target Role: Solutions Engineer
Candidate Context: $STRUCTURED_DATA

Task: How does the candidate's experience at Fusionary (translating business requirements to implementations) prove they can lead technical sales or post-sales implementations?
Constraint: Be specific about the 'Translation' skill.
EOF
)

echo "== Case: Solutions Engineering Alignment =="
call_ollama "$SE_PROMPT"
