# Mistral Vibe Tool Mapping

Skills speak in actions ("dispatch a subagent", "create a todo", "read a file"). On Mistral Vibe these resolve to the tools below.

| Action skills request | Mistral Vibe equivalent |
| --- | --- |
| Read a file | `read_file` |
| Create a new file | `write_file` |
| Edit a file | `edit` |
| Run a shell command | `bash` (or `git_bash` / `powershell` on native Windows) |
| Search file contents | `bash` with `rg` or `grep` |
| Find files by name | `bash` with `find` or `rg --files` |
| Fetch a URL | `connector_web_search_open_url` |
| Search the web | `connector_web_search_web_search` |
| Invoke a skill | `skill` tool with the skill name (e.g. `skill("brainstorming")`) |
| Dispatch a subagent | `agents_spawn` — spawn a subagent by `config_name` (e.g. `explore` for read-only exploration, or a custom subagent from `~/.vibe/agents/`) |
| Create / update todos | `todo` tool (action: "write" to replace the list, "read" to view) |
| Ask the user a question | `ask_user_question` |

## Skill invocation

Mistral Vibe has a native `skill` tool. To invoke a Superpowers skill, call `skill` with the skill name. The bootstrap (`using-superpowers`) is injected automatically at `session_start` via the plugin hook — you are already following it, do not re-load it.

## Subagent dispatch

Use `agents_spawn` to delegate work to isolated subagents. The built-in `explore` subagent is read-only and suited for codebase exploration. Custom subagents can be defined in `~/.vibe/agents/*.toml` with `agent_type = "subagent"`. If no subagent capability is available, do the work inline rather than inventing tool calls.

## Task tracking

Use the `todo` tool for progress tracking. Call `todo` with `action: "write"` and a full list of items (each with `id`, `content`, `status`, `priority`) to replace the list. Call with `action: "read"` to see current todos.

## Instructions file

When a skill mentions "your instructions file", on Mistral Vibe this is **`AGENTS.md`** in the project root (loaded hierarchically from the project root up through the trust chain).
