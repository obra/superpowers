# vmlpowers-frontend

Frontend skills for vmlpowers. This plugin holds five skills and one agent:

- `writing-frontend-code`: VML frontend coding conventions
- `designing-frontend-ui`: UI design gate
- `writing-e2e-tests`: Playwright end-to-end tests
- `evaluating-frontend-readiness`: frontend readiness evaluation
- `designing-auda-ui`: Auda (auda.dev) brand rules from the visual identity guidelines 1.0, tokens, data-view proposals, contrast checker and brand lint
- `frontend-auditor` agent: audits frontend code against the skills

## Install

Install it alongside the core `vmlpowers` plugin from the same marketplace. The core plugin detects these skills when they appear in the skill list and works as before without them.

## Prerequisites

The external `frontend-design` plugin is recommended for the design gate's Route B. If it is not installed, Route B then designs in-repo following `writing-frontend-code`.

## Checking the plugin

After editing this plugin or the core hand-off lines, run `scripts/check-frontend-plugin.sh --all` from the repo root. It needs the `claude` CLI and `jq`.
