# omp (Oh My Pi) Tool Mapping

Skills speak in actions ("dispatch a subagent", "create a todo", "read a file"). On omp these resolve to the tools below. Trust your actual tool list over this table when they disagree.

| Action skills request | omp equivalent |
|---|---|
| Read a file, a directory listing, or a URL | `read` (append `:raw` to a URL for the original HTML) |
| Create a new file | `write` |
| Edit a file | `edit` |
| Run a shell command | `bash` |
| Search file contents (literal or regex) | `grep` |
| Search for behavior or an unknown location | `find` |
| Find files by name | `glob` |
| Search the web | `web_search` |
| Invoke a skill | no skill tool: `read skill://<name>` (append `/<path>` for one of its files); `/skill:<name>` when `skills.enableSkillCommands` is on. A skill written elsewhere as `superpowers:<name>` resolves here as `skill://<name>` — the prefix is not part of the name |
| Dispatch a subagent (`Subagent (general-purpose):` template) | `task` — omit `agent` for the default `task` agent; name `scout` for read-only research or `sonic` for mechanical work |
| Multiple parallel dispatches | one `task` call with a `tasks[]` batch |
| Task tracking ("create a todo", "mark complete") | main session: `todo`. A dispatched subagent has no `todo` — it is parent-owned — so track steps in your brief or final report |
| Ask the user a question | main session: `ask` (one HTML form; blocks until answered). A dispatched subagent has no `ask`: raise the question in your final report, or message the main agent with `write agent://Main` |
| Wait for dispatched agents | `wait`, only when blocked — results otherwise arrive on their own |
| Follow up with a dispatched agent (fix rounds) | `write agent://<id>` with a message to the live agent |

## Instructions file

When a skill mentions "your instructions file", on omp this is **`.omp/AGENTS.md`** — the user file in the active agent directory (`~/.omp/agent/AGENTS.md`) and a project file read from the nearest non-empty `.omp/` directory walking toward the repo root. omp also discovers other tools' project-level context files, but never their home-directory config.

Dispatched subagents do not inherit context files named `AGENTS.md` (other file names pass through). Any rule a child must follow — coding standards, commit conventions, reporting format — goes into its brief.

## Personal skills directory

User-authored skills live in **`~/.omp/agent/skills/`**; project skills sit under the project's `.omp/` directory (the `native` provider, highest precedence). omp also loads the cross-runtime **`~/.agents/skills/`** pool (its `agents` provider), any `skills.customDirectories` from `~/.omp/agent/config.yml` (these override a same-named provider skill), and auto-learned skills under `~/.omp/agent/managed-skills/` (written only by the `manage_skill` tool, lowest precedence). Each skill is `<skills-root>/<skill-name>/SKILL.md`; nested groups are not discovered.

## Subagent dispatch

Children start with no conversation context: each brief carries the full task, its target files and its acceptance criteria. Every item takes its own `task` and a `solutionSpace` (how open-ended the assignment is). A `tasks[]` batch takes one required shared `context`, rendered into every child's system prompt — put the common contract there once instead of repeating it per task. Fill prompt templates (`implementer-prompt.md`, `task-reviewer-prompt.md`) before dispatching, exactly as on other harnesses.

## Plan mode

Plan mode is a read-only mode the **user** toggles (`plan.enabled`; `Alt+Shift+P`; `--plan-yolo` for a headless plan-then-run flow). There is no agent-side enter/exit tool; while the session is in plan mode, tool access is restricted.

## Worktrees

omp has no worktree tool, so take the `git worktree` path through `bash`. When `worktree.clone` is enabled, a literal `git worktree add` is rewritten to the clone-backed worktree helper.
