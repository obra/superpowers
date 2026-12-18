# Antigravity CLI (`agy`) Tool Mapping

Skills speak in actions ("dispatch a subagent", "create a todo", "read a file", "pick a model tier"). On the Antigravity CLI (`agy`) these resolve to the tools below.

| Action skills request | Antigravity CLI equivalent |
| :--- | :--- |
| Dispatch a subagent (`Subagent (general-purpose):` template) | `invoke_subagent` with a built-in `TypeName` — `self` for full-capability work, `research` for read-only (plus optional `Workspace`: `inherit`, `branch`, or `share`) |
| Resume or message an existing subagent | `send_message` with the subagent's `conversationId`; inspect or stop with `manage_subagents` (`list` / `kill` / `kill_all`) |
| Task tracking ("create a todo", "mark complete") | `update_steps` — maintains the live checklist of ordered steps (`pending`, `in_progress`, `done`, `skipped`, `failed`). **Not** `manage_task`, which manages background commands/timers. |
| Read, create, or edit files | `read_file`, `write_file`, `edit_file` (pass `ArtifactMetadata` on `write_file`/`edit_file` only for artifact files in the artifact directory) |
| Run shell commands or background servers | `run_command` (use `IsDaemon: true` for long-running servers/watchers); manage background tasks with `manage_task` |
| Ask clarifying multiple-choice questions | `ask_question` |
| Isolated workspace / worktree for a subagent | `invoke_subagent` with `Workspace: "branch"` or `"share"` (or `git worktree` when working directly) |

## Task tracking

Use **`update_steps`** whenever a skill asks to create a todo list or track multi-step progress:

- Always send the full ordered list (each call replaces the previous checklist).
- Mark active step(s) `in_progress` in parallel with the first tool call of that step, and update steps to `done` as you advance.
- Do **not** use `manage_task` for checklists — `manage_task` controls background shell tasks and timers (`list`/`status`/`send_input`/`kill`).
- *(Legacy note: older Antigravity IDE versions without `update_steps` used `write_to_file` / `replace_file_content` on a task artifact; on current `agy` CLI use `update_steps`, `write_file`, and `edit_file`.)*

## Model selection (`invoke_subagent`)

`invoke_subagent` accepts a `Model` tier enum rather than provider-specific model IDs (e.g., `haiku`/`sonnet`/`opus`):

| Skill role / complexity tier | `invoke_subagent` `Model` value |
| :--- | :--- |
| Session default (no tier override needed) | `inherit` (default) |
| Trivial / high-volume / mechanical transcription | `flash_lite` |
| Simple / fast bounded tasks | `flash` |
| Complex architecture, debugging, or final whole-branch review | `pro` (or `inherit` if the session already runs a frontier model) |

Only override `Model` away from `inherit` when a workflow's tiering guidance calls for a lighter/heavier tier or the user asks for a specific model tier.
