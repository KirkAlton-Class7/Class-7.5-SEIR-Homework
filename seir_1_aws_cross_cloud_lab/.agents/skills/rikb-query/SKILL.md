---
name: rikb-query
description: Look up or explain a specific repository fact, design decision, component, or dependency using targeted RIKB evidence.
---

# rikb-query

## Locate context

Resolve the target project from the user's request or current project instructions; do not assume the enclosing Git root is the intended project in a monorepo. Let `REPO` be that project root. From this skill directory, `../../..` is the skill host root. Use its `rikb/framework/` as `FRAMEWORK` when installed, or the host root itself when it contains `rikb-system-prompt.md` (Golden authoring). Never use the Golden template as the target knowledge base by accident. Paths below are relative to `FRAMEWORK` unless prefixed with `rikb/`, which is relative to `REPO`.

Read `rikb-codex-skills.md` for installation, source ownership, and tool contracts. Use the local `rikb/index.yaml` and `rikb/retrieval-policy.yaml` for targeted retrieval when present. Follow project instructions and the user's scope. Missing framework or tools: report the exact missing path, use available source evidence, and mark checks skipped; do not fabricate successful execution or silently initialize a repository.

## Workflow

Start at local `rikb/index.yaml`; select the smallest relevant set of current artifacts using `rikb/retrieval-policy.yaml`. Inspect referenced source before relying on consequential or stale claims. Answer the specific question with repository-relative evidence links and distinguish observations, inference, conflicts, and unknowns. Expand retrieval only when the first evidence is insufficient. If no RIKB exists, answer from scoped source inspection and say so. Do not initialize, rewrite knowledge, or create snapshots for a read-only question. If asked to remember or correct a fact, switch to the update workflow within the authorized scope.
