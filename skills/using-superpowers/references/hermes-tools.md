# Hermes Agent Tool Mapping

Skills speak in actions ("dispatch a subagent", "create a todo", "read a file"). On Hermes Agent these resolve to the tools below.

## Tools

| Action skills request | Hermes tool |
|---|---|
| Read a file | `read_file` |
| Create a new file | `write_file` |
| Edit a file (targeted patch) | `patch` |
| Run a shell command | `terminal` |
| Search file contents | `search_files` |
| Find files by name | `terminal` with `find` |
| Fetch a URL / read a webpage | `web_extract(urls=[...])` |
| Search the web | `web_search(query=...)` |
| Dispatch a subagent | `delegate_task(tasks=[{"goal": ..., "context": ...}])` |
| Task tracking | `todo_list` |
| Invoke a skill | `skill_view("superpowers:skill-name")` |

## Instructions file

When a skill mentions "your instructions file," on Hermes Agent this is **`AGENTS.md`** in the project directory, or
**`SOUL.md`** in the Hermes home directory — `$HERMES_HOME` when set, otherwise `~/.hermes` on macOS and Linux
(`%LOCALAPPDATA%\hermes` on Windows).

## Invoking a skill

Hermes Agent has a `skills` toolset with `skill_view` and `skills_list` tools.
To invoke a superpowers skill, use:

```
skill_view("superpowers:brainstorming")
skill_view("superpowers:test-driven-development")
```

If `skill_view` cannot find a superpowers skill (it may not appear in the catalog
until the plugin fully registers it), fall back to reading the SKILL.md directly:

```
read_file(path="<hermes home>/plugins/superpowers/skills/<skill-name>/SKILL.md")
```

`<hermes home>` is `$HERMES_HOME` when set, else `~/.hermes` (`%LOCALAPPDATA%\hermes` on Windows). A named profile keeps
its plugins under `<hermes home>/profiles/<profile>/plugins/superpowers/skills/<skill-name>/SKILL.md`; the plugin's own
bootstrap prints the directory it was loaded from, which is the safest source.

This fallback is the same mechanism used by other harnesses without native skill loading.

## Subagent dispatch

Use `delegate_task` to spawn isolated subagents for parallel or sequential workstreams:

```
delegate_task(tasks=[{"goal": "...", "context": "..."}])
```

Every parallel child goes in that one `tasks` array — its length is the concurrency ask, capped by
`delegation.max_concurrent_children` (a larger batch is refused). The handler also still accepts the pre-`tasks` shape
(top-level `goal`/`context`/`output_schema`, wrapped into a one-entry batch) and a `role` it **ignores** — capability is
depth-derived — so neither is worth teaching a skill. There is no `toolsets`/`enabled_toolsets` argument: children
inherit the parent's toolset.

If `delegate_task` is unavailable, do the work inline rather than inventing tool calls.

## Task tracking

Use `todo_list` for task tracking within a session. The pre-rename name `todo` still resolves as a legacy alias, but
`todo_list` is the one advertised. For multi-agent task boards, use the `hermes kanban` CLI if available. Treat older
`TodoWrite` references as the task-tracking action.
