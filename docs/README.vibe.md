# Superpowers for Mistral Vibe

## Installation

Superpowers is a native [Agent Plugins 1.0](https://agent-plugins.org) plugin for Mistral Vibe.

### User scope (all projects)

Symlink or clone this repository into your Vibe plugins directory:

```bash
mkdir -p ~/.vibe/plugins
ln -s /path/to/superpowers ~/.vibe/plugins/superpowers
```

Or clone directly:

```bash
git clone https://github.com/obra/superpowers.git ~/.vibe/plugins/superpowers
```

### Project scope (single project)

```bash
mkdir -p .vibe/plugins
ln -s /path/to/superpowers .vibe/plugins/superpowers
```

> Project-scope plugins require the folder to be trusted. Start Vibe in the
> project directory and accept the trust prompt, or use `--trust`.

### Reload

Start a new Vibe session, or run `/reload` in an existing one to pick up the
plugin without restarting.

## How it works

At every session start, Vibe runs the plugin's `session_start` hook
(`ai.mistral.vibe/hooks.toml`), which reads `skills/using-superpowers/SKILL.md`
and injects it into the model's context wrapped in `<EXTREMELY_IMPORTANT>` tags.
This bootstrap teaches the model that skills exist and that it must invoke a
relevant skill before any action.

The 16 Superpowers skills are discovered natively by Vibe from the plugin's
`skills/` directory and are invocable via the `skill` tool.

## Verification

Start a fresh Vibe session and send:

> Let's make a react todo list

The `brainstorming` skill should auto-trigger **before** any code is written.

For a quick smoke check, ask:

> What are your superpowers?

The model should describe the available skills.

## Tool mapping

See `skills/using-superpowers/references/vibe-tools.md` for the mapping between
Superpowers actions and Mistral Vibe's native tools.

## Updating

```bash
cd ~/.vibe/plugins/superpowers && git pull
```

Then `/reload` in Vibe or start a new session.
