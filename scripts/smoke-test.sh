#!/usr/bin/env bash
set -euo pipefail

namespace="${KAGENT_NAMESPACE:-kagent}"
agent="${KAGENT_AGENT:-hub-orchestrator}"
task="${KAGENT_SMOKE_TASK:-Compare a hub-and-spoke architecture with a linear agent chain. Ask the research worker for benefits and the review worker to challenge them, then give me your synthesized recommendation.}"

command -v jq >/dev/null || {
  echo "jq is required" >&2
  exit 1
}

session_id="$(
  kagent agent session create \
    --namespace "$namespace" \
    --agent "$agent" \
    --output-format json | jq -er '.session.id'
)"

echo "Session: $session_id"
kagent agent invoke \
  --namespace "$namespace" \
  --session "$session_id" \
  --task "$task" \
  --stream

