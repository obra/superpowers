## Tool Mapping for Antigravity (Project-Local)

When Superpowers skills request actions, substitute Antigravity CLI equivalents:

- Create or update todos → Antigravity's todo tool (or track the plan in a markdown file)
- `Subagent (general-purpose):` → Antigravity's subagent tool
- Invoke a skill → Antigravity's native `skill` tool
- Read files → `read`
- Create, edit, or delete files → `write`, `edit`
- Run shell commands → `bash`
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`

Antigravity discovers project-local skills in `.antigravity/skills/` or through `agy plugin install`.
