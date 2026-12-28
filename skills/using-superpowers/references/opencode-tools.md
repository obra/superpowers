## Tool Mapping for OpenCode

When Superpowers skills request actions, substitute OpenCode equivalents:

- Create or update todos → `todowrite` when available (`experimental.todo`); otherwise track the plan in a markdown file instead
- `Subagent (general-purpose):` → `subagent` with `agent: "general"` (give it `description` and `prompt`; pass `sessionID` to continue a previous subagent)
- Invoke a skill → OpenCode's native `skill` tool. Skill ids are bare names, so drop the `superpowers:` prefix skills use when they name each other (`superpowers:brainstorming` → `skill` with `name: "brainstorming"`)
- Read files → `read`
- Create, edit, or delete files → use `patch` with `patchText` when available; otherwise use `write` to create or overwrite files, `edit` for targeted changes, and `shell` for deletion
- Run shell commands → `shell` (`command`, `workdir`, `timeout`, `background`)
- Search files → `grep`, `glob`
- Fetch a URL → `webfetch`
- Search the web → `websearch`

OpenCode discovers skills in `.opencode/skills/`, `~/.opencode/skills/`, or through a plugin registered via `opencode plugin add`.
