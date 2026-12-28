## Tool Mapping for Cursor

When Superpowers skills request actions, substitute Cursor equivalents:

- Create or update todos → Cursor's todo tool (or track the plan in a markdown file)
- `Subagent (general-purpose):` → Cursor's `agent` tool with `agentType: "general"` (or `"explore"` for codebase exploration)
- Invoke a skill → Cursor's native skill system; load the relevant `SKILL.md` with `read`
- Read files → `read`
- Create, edit, or delete files → `write`, `edit`, `apply_patch`
- Run shell commands → `bash`
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`

Cursor discovers skills in `.cursor/skills/` or `~/.cursor/skills/`.
