#!/usr/bin/env bash
# Smoke test for Anthropic-Cybersecurity-Skills.
# Run from the repo root: bash .claude/skills/run-anthropic-cybersecurity-skills/smoke.sh
# Exit 0 = all checks passed.

set -euo pipefail
PASS=0; FAIL=0

ok()   { echo "  PASS  $*"; PASS=$((PASS+1)); }
fail() { echo "  FAIL  $*"; FAIL=$((FAIL+1)); }

echo "=== Single-skill validation (expect PASS) ==="
out=$(python3 tools/validate-skill.py skills/hunting-for-anomalous-powershell-execution/ 2>&1)
echo "$out"
echo "$out" | grep -q "Passed: 1" && ok "single skill passes" || fail "single skill did not pass"

echo ""
echo "=== Intentionally broken skill (expect FAIL + 3 errors) ==="
tmp=$(mktemp -d)
cat > "$tmp/SKILL.md" <<'EOF'
---
name: BAD_SKILL!
description: Too short
domain: cybersecurity
subdomain: threat-hunting
tags: [only-one]
---
# Bad
EOF
out=$(python3 tools/validate-skill.py "$tmp" 2>&1) || true
echo "$out"
echo "$out" | grep -q "Failed: 1" && ok "bad skill reported as failed" || fail "bad skill not caught"
echo "$out" | grep -q "kebab-case"     && ok "name error reported"        || fail "name error missing"
echo "$out" | grep -q "Description too short" && ok "description error"  || fail "description error missing"
echo "$out" | grep -q "at least 2 tags"       && ok "tags error reported" || fail "tags error missing"
rm -rf "$tmp"

echo ""
echo "=== Full library validation (expect 754 passed, 0 failed) ==="
out=$(python3 tools/validate-skill.py --all 2>&1)
echo "$out" | tail -5
echo "$out" | grep -q "Passed: 754" && ok "all 754 skills pass" || fail "not all skills passed"
echo "$out" | grep -q "Failed: 0"   && ok "zero failures"       || fail "some failures present"

echo ""
echo "=== index.json sanity check ==="
count=$(python3 -c "import json; d=json.load(open('index.json')); print(len(d['skills']))")
[ "$count" -eq 754 ] && ok "index.json has 754 entries" || fail "index.json entry count is $count"

echo ""
echo "================================================"
echo "Results: PASS=$PASS  FAIL=$FAIL"
[ "$FAIL" -eq 0 ] && echo "ALL CHECKS PASSED" && exit 0 || echo "SOME CHECKS FAILED" && exit 1
