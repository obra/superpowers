#!/usr/bin/env bash
# Cursor Desktop workaround for superpowers
# This script creates a .cursor/hooks.json file with superpowers' sessionStart hook,
# which is ignored by Cursor Desktop when installed via plugin manifest on Windows.

# Create .cursor directory if not exists
mkdir -p ~/.cursor

# Create hooks.json if not exists
cat > ~/.cursor/hooks.json << 'EOF'
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "command": "./hooks/run-hook.cmd session-start"
      }
    ]
  }
}
EOF

echo "Cursor hooks.json created at ~/.cursor/hooks.json"