# Launching the independent critic

Kaari has one critic role. Claude Code and Codex are runtimes; Opus is the configured
Claude model. A critic checkpoint is valid only when a distinct runtime agent/thread
performed it.

## Portable launch contract

1. Finish and lock the exact maker-owned input paths. Compute the checkpoint's canonical
   package SHA-256. Autonomous first-pass design archives all eleven design-package roles
   in a manifest whose columns are package role, archived path, SHA-256, source role, source
   SHA-256, viewport, tool, renderer version, and capture time. Each render row binds its
   archived source role/digest, viewport, tool/version, and timestamp. The
   validator decodes every PNG, inspects every source, and includes manifest metadata in the
   package digest. Include that computed digest in the delegation prompt.
2. Launch a fresh `product-critic`; do not reuse the maker thread and do not ask the maker
   to role-play review. Name the checkpoint, paths, digest, rubric, browser widths, and
   expected structured return. At steps 5, 11, and 18, also pass the complete pinned
   design-corpus manifest/revision, recorded inventory, selected source paths/digests,
   direct-observation evidence, and structural-quality reference.
3. The critic verifies the digest before inspecting. It may write only critic-owned
   captures under `design/` and its structured review result; it never edits maker sources
   or implementation.
4. Record the runtime-issued parent and critic IDs, agent type, configured model,
   ordered timestamps, reviewed digest, local imported-result anchor, and runtime
   verification type in the single receipt table in `REVIEW.md`. The local result echoes
   receipt/checkpoint/agent/digest/outcome/findings and retains the runtime transcript or
   hook reference. The critic task and result IDs must be unique.
5. Import the critic's result without paraphrasing away findings. The maker corrects the
   sources, then a fresh critic launch performs any required recheck.

If the runtime cannot create a separate agent or expose an inspectable agent/thread ID,
the critic gate stays blocked. A maker-authored review is never the fallback.

The file validator proves package/result consistency; it cannot cryptographically prove
provider telemetry. Mark runtime verification as `verified_hook` only with captured hook
evidence, or `runtime_child_thread` when the runtime exposes an inspectable child. A bare
runtime URI or unverified self-attestation cannot close a gate.

## Claude Code and Opus

The project mirror `.claude/agents/product-critic.md` is a project-scoped Claude Code
subagent and selects `model: opus`. In an interactive session, guarantee delegation with:

```text
@agent-product-critic Review <checkpoint> against locked package <sha256> at <paths>.
```

Natural-language naming can delegate but does not guarantee it. `claude --agent
product-critic` instead starts an entire separate critic session; that is acceptable only
when its independent session ID and transcript are recorded. Claude Code's
`SubagentStart`/`SubagentStop` hooks expose `agent_id`, `agent_type`, parent `session_id`,
and the subagent transcript path. Hooks can harden provenance, but Kaari does not add a
third hook surface: teams may capture those events through their existing runtime policy.
Without telemetry, record `opus` as configured rather than claiming the serving model was
independently verified.

## Codex

Copy the two adapters in `runtimes/codex/agents/` to project-scoped `.codex/agents/`.
Ask Codex directly to spawn a fresh `product-critic` subagent for the checkpoint and wait
for its result. The app and IDE expose the child thread; the CLI uses `/agent` to inspect
it. The project `AGENTS.md` and this skill make delegation mandatory instead of relying on
proactive behavior.

Codex `SubagentStart` and `SubagentStop` hooks expose the parent `session_id`, `turn_id`,
unique `agent_id`, `agent_type`, active model, and—on stop—the agent transcript path. If a
team already uses hooks, bind those fields to the receipt. The project TOML config keeps
the critic on high reasoning effort while leaving the model inheritable and replaceable.

## Required critic launches

- research synthesis checkpoint at step 5;
- assumption challenge at step 7;
- autonomous step-11 first pass and a separate post-revision recheck;
- accessibility at step 14;
- independent running-product evaluation at step 18; and
- release/non-production policy record at step 19.

Human-gated step 11 uses the named human instead of the two autonomous critic launches.
All other critic-owned lifecycle steps still require the independent critic.
