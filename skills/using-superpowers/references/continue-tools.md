## Tool Mapping for Continue CLI

When Superpowers skills request actions, substitute Continue CLI equivalents:

- Create or update todos → Continue's todo tool (or track the plan in a markdown file)
- `Subagent (general-purpose):` → Continue's `subagent` tool
- Invoke a skill → Continue's skill system; load the relevant `SKILL.md` with `read`
- Read files → `read`
- Create, edit, or delete files → `write`, `edit`
- Run shell commands → `bash`
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`
