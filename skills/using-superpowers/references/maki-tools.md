# Maki Tool Mapping

Skills speak in actions ("dispatch a subagent", "create a todo", "read a file"). On Maki these resolve to the tools below.

| Action skills request | Maki equivalent |
| --- | --- |
| Invoke a Superpowers skill | `read` on `<skills directory>/<skill-name>/SKILL.md` with `limit: 0` |
| Dispatch a subagent (`Subagent (general-purpose):` template) | `task` with `subagent_type: "general"` |
| Task tracking ("create a todo", "mark complete") | `todo_write` |
| Ask your human partner a question | `question`, or plain text |

## Invoking a skill

Maki's `skill` tool only lists skills from the user's and the project's own skill directories, so it does not find Superpowers skills. Reading a Superpowers `SKILL.md` with `read` is the supported way to invoke it on Maki. Files that a skill refers to are relative to that skill's directory.

## Subagents

`task` defaults to `subagent_type: "research"`, which is read-only. Pass `"general"` for any subagent that has to change files or run commands. Choose a model with `model_tier` (`"strong"`, `"medium"`, or `"weak"`).

Subagents do not receive the Superpowers bootstrap. When a subagent has to follow a skill, put the absolute path of its `SKILL.md` in the prompt.

`resume` only continues a task that failed or was interrupted. A subagent that finished cannot be resumed: when a skill says to resume one, dispatch a new `general` subagent with the original brief, the earlier report, and the new findings.

## Instructions file

When a skill mentions "your instructions file," on Maki this is `AGENTS.md` in the project directory.
