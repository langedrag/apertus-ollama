#!/bin/bash
# The quality and identity checks again with thinking off (think:false), the setting the sibling packages' numbers use.
# Apertus thinks by default through Ollama without declaring the capability, so test.sh's runs have thinking on
# (and 2048 tokens, which cut off some answers); results/quality and results/identity-*.json keep those.
# Run in the work folder:  scripts/test-nothink.sh > test-nothink.log 2>&1
set -euo pipefail
. venv/bin/activate
U=http://localhost:11434
T=apertus-v1.5-8b:8b
log() { echo "$(date -Is) $*"; }
for q in q8_0 q4_K_M; do
  log "identity, thinking off $T-$q"
  python scripts/identity_check.py ollama $U $T-$q results/identity-nothink-$q.json nothink
done
log "quality, thinking off"
THINK_OFF=1 python scripts/quality_check.py $U datasets results/quality-nothink $T-q8_0 $T-q4_K_M
log "done"
