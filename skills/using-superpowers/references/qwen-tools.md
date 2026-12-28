## Tool Mapping for Qwen CLI

When Superpowers skills request actions, substitute Qwen CLI equivalents:

- Create or update todos → Qwen CLI's todo tool (or track the plan in a markdown file)
- `Subagent (general-purpose):` → Qwen CLI's subagent tool
- Invoke a skill → Qwen CLI's skill system; load the relevant `SKILL.md` with `read`
- Read files → `read`
- Create, edit, or delete files → `write`, `edit`
- Run shell commands → `bash`
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`
