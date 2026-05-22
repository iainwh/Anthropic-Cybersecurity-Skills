---
name: run-anthropic-cybersecurity-skills
description: >-
  Run, validate, test, or verify the Anthropic-Cybersecurity-Skills repository.
  Use when asked to run the app, validate skills, check skill metadata,
  smoke-test the library, or confirm a new skill is correct. Drives
  tools/validate-skill.py and the smoke harness.
---
# Run — Anthropic-Cybersecurity-Skills

This repository is a static library of 754 YAML+Markdown cybersecurity skill
files. Its only runnable surface is `tools/validate-skill.py`, a stdlib-only
Python 3.8+ CLI that validates SKILL.md frontmatter. No install step needed.

---

## Prerequisites

- Python 3.8+ (already present; stdlib only — no `pip install` required)

Confirm: `python3 --version`

---

## Run (agent path) — smoke harness

Run the full smoke script from the repo root:

```bash
bash .claude/skills/run-anthropic-cybersecurity-skills/smoke.sh
```

Expected output (all 8 checks pass):

```
=== Single-skill validation (expect PASS) ===
  PASS  single skill passes

=== Intentionally broken skill (expect FAIL + 3 errors) ===
  PASS  bad skill reported as failed
  PASS  name error reported
  PASS  description error
  PASS  tags error reported

=== Full library validation (expect 754 passed, 0 failed) ===
  PASS  all 754 skills pass
  PASS  zero failures

=== index.json sanity check ===
  PASS  index.json has 754 entries

Results: PASS=8  FAIL=0
ALL CHECKS PASSED
```

Exit code 0 = pass. Exit code 1 = one or more checks failed.

---

## Run (direct invocations)

**Validate a single skill directory:**

```bash
python3 tools/validate-skill.py skills/hunting-for-anomalous-powershell-execution/
```

Expected: `PASS hunting-for-anomalous-powershell-execution` and `Passed: 1  Failed: 0`.

**Validate all 754 skills:**

```bash
python3 tools/validate-skill.py --all
```

Expected: `Total: 754  Passed: 754  Failed: 0`. Takes ~3 seconds.

**Validate a new skill you just wrote:**

```bash
python3 tools/validate-skill.py skills/your-new-skill-name/
```

---

## What the validator checks

Required frontmatter fields: `name`, `description`, `domain`, `subdomain`, `tags`

- `name` — kebab-case, 1–64 chars
- `description` — string, ≥50 chars
- `domain` — must be `cybersecurity`
- `subdomain` — must be a value from the allowed list (see `tools/validate-skill.py`)
- `tags` — list with ≥2 items

Exit codes: 0 = all pass, 1 = any fail.

---

## Gotchas

- `((PASS++))` in bash post-increments: when PASS=0 the expression evaluates to
  0 (false), causing `|| fail` to also fire. Use `PASS=$((PASS+1))` instead.
  The smoke script already does this correctly.
- ANSI color codes in the validator output (`[92m`, `[91m`) do not interfere
  with `grep` — they are included in the captured string and pattern-matched
  against the plain text portion.
- Running `--all` from a directory other than the repo root produces "No skill
  directories found" — the validator uses a relative `skills/*/` glob. Always
  run from the repo root.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `No skill directories found` | Run from repo root, not from `tools/` or a subdirectory |
| `SKILL.md not found` | Pass the *directory* path, not the file path: `skills/foo/` not `skills/foo/SKILL.md` |
| Name validation fails on valid-looking name | Check for uppercase letters or special chars — only lowercase, digits, and hyphens allowed |
| Description flagged too short | Minimum is 50 characters; use a folded scalar (`>-`) for multiline descriptions |
