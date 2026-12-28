## Tool Mapping for GitHub Copilot

When Superpowers skills request actions, substitute GitHub Copilot equivalents:

- Create or update todos → Copilot's todo tool (or track the plan in a markdown file)
- `Subagent (general-purpose):` → Copilot's agent/skills system
- Invoke a skill → Copilot CLI's native `skill` tool
- Read files → `read`
- Create, edit, or delete files → `write`, `edit`
- Run shell commands → `bash`
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`

GitHub Copilot discovers skills in `.github/copilot/skills/` or `~/.github/copilot/skills/`.
