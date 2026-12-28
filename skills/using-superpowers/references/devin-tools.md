## Tool Mapping for Devin CLI

When Superpowers skills request actions, substitute Devin equivalents:

- Create or update todos → Devin's todo tool (or track the plan in a markdown file)
- `Subagent (general-purpose):` → Devin's `delegate_task` or `subagent` tool
- Invoke a skill → Devin's native skill system (`skill_view` or similar)
- Read files → `read_file`
- Create, edit, or delete files → `write_file`, `edit_file`
- Run shell commands → `run_shell_command`
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`

Devin discovers skills in `.devin/skills/` or `~/.devin/skills/`.
