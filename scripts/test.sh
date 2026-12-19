#!/bin/bash
# Tests of the two Ollama models that build.sh made, on the same machine. Needs the venv (transformers) and datasets.
# Run in the work folder:  scripts/test.sh > test.log 2>&1
# Each step logs one line; a failed check stops the script (set -e).
set -euo pipefail
. venv/bin/activate
U=http://localhost:11434
T=apertus-v1.5-8b:8b
log() { echo "$(date -Is) $*"; }
mkdir -p results datasets

log "datasets"
for l in swe_Latn fra_Latn ita_Latn pol_Latn ell_Grek bul_Cyrl arb_Arab; do
  [ -f datasets/belebele-$l.jsonl ] || curl -sL -o datasets/belebele-$l.jsonl https://huggingface.co/datasets/facebook/belebele/resolve/7899cdfa4e1e0d733fd77c848e2c273cb1d32be2/data/$l.jsonl; done
[ -f datasets/gsm8k.jsonl ] || curl -sL -o datasets/gsm8k.jsonl https://raw.githubusercontent.com/openai/grade-school-math/b0bb162abedc65e1fdd8e93ed090fd7598ee68bc/grade_school_math/data/test.jsonl
(cd datasets && sha256sum -c ../results/datasets.sha256)

for q in q8_0 q4_K_M; do
  m=$T-$q
  F=${q^}   # the file's quantization name (Q8_0, Q4_K_M); its sha256 names the blob the runner loads
  log "render check $m"
  curl -s $U/api/chat -d "{\"model\":\"$m\",\"stream\":false,\"messages\":[{\"role\":\"user\",\"content\":\"Hi\"}],\"think\":false}" > /dev/null
  sha=$(grep " apertus-v1.5-8b-$F.gguf" results/sha256.txt | awk 'NR==1' | cut -d' ' -f1)
  [ -n "$sha" ] || { log "STOP no hash for $F"; exit 1; }
  port=$(pgrep -a llama-server | grep "sha256-$sha" | sed -n 's/.*--port \([0-9]*\).*/\1/p' | awk 'NR==1')
  [ -n "$port" ] || { log "STOP no runner for $m"; exit 1; }
  python scripts/render_check.py Apertus-v1.5-8B http://127.0.0.1:$port results/render-check-$q.json
  log "smoke $m"
  python scripts/smoke_test.py $U $m results/smoke-$q.json
  log "identity $m"
  python scripts/identity_check.py ollama $U $m results/identity-$q.json
done

log "quality"
python scripts/quality_check.py $U datasets results/quality $T-q8_0 $T-q4_K_M
log "done"
