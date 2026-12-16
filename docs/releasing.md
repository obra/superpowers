# Releasing Superpowers

This is the release process for Superpowers. Releases go through two PRs: the release notes and version bump land on `dev`, then a release PR merges `dev` into `main`. After that come the tag, the GitHub release, the marketplace bump, and the Codex package.

## Versioning

Superpowers uses semver, `MAJOR.MINOR.PATCH`, and tags look like `vX.Y.Z`.

- **Patch:** fixes and skill tuning that doesn't change how you use Superpowers.
- **Minor:** new skills, new harness support, or new behavior.
- **Major:** a rebuilt core skill or a change that breaks how people use Superpowers. v7.0.0 rebuilt brainstorming.

## Before you start

1. Look for an open release PR or release-notes PR first. Other agents sometimes prepare one too; v7.0.0 had a competing PR (#2486).
2. Bring `dev` up to date, then merge `main` into `dev` (`Merge main into dev before the vX.Y.Z release`). Fixes sometimes land on `main` as cherry-picks and need to come back to `dev` before the release.
3. Find what's shipping. `git log vX.Y.Z..dev` isn't useful, because each tag sits on `main`'s squash commit, which isn't in `dev`'s history. Instead, diff the trees (`git diff vX.Y.Z dev --stat`) and read the commits on `dev` after the last `Merge main back into dev after the vX.Y.Z release` commit.

## 1. Release notes

Add a section at the top of `RELEASE-NOTES.md`, below the title:

```markdown
## vX.Y.Z (YYYY-MM-DD)
```

Edit `RELEASE-NOTES.md` directly. Don't draft the notes in a separate doc or artifact.

### Structure

- **A lead paragraph** saying what this release does for you, starting with the biggest change.
- **One `###` section per skill or harness**, such as `### Brainstorming`, `### Hooks`, `### OpenCode`, or `### Subagent-Driven Development and Executing Plans`. Put the biggest change first. Small fixes to scripts and tooling go under `### Maintenance` at the end.
- **One bullet per change.** Start with a bold sentence that says what works now, then explain what was wrong and why. End with credits and PR/issue numbers in parentheses, for example: `Thanks @someone for the report. (#2189, #2592)`.
- **Thank people by GitHub handle** for reports, measurements, and fixes. Thank everyone who tested or sent transcripts at the end of the section they helped with.
- **Give evidence when you have it.** If an eval measured a behavior change, give the numbers ("asked a bare 'which one?' in 8 of 8 runs; this release laid out the options in 8 of 8").

### Voice

- **Active voice.** "We rebuilt brainstorming from scratch," not "Brainstorming was rebuilt."
- **Say what's better.** Lead with what the new version does well, not what the old one did badly. When a change brings Superpowers back to what it was always for, say so. For v7.0.0, the lead said brainstorming does "a much better job of what it was always for: helping you work out what you actually want and put it into words."
- **Plain, concrete words.** Prefer "works better" to inflated phrasing. Read `elements-of-style:writing-clearly-and-concisely` before drafting.
- **Write for users, not maintainers.** Describe what changed in their sessions, not the internals.

## 2. Version bump

Use the bump script. It updates every manifest listed in `.version-bump.json` (12 files across the Claude Code, Cursor, Codex, Devin, Kimi, Antigravity, Muse, Hermes, and Gemini manifests, plus `package.json`):

```bash
./scripts/bump-version.sh --check     # current versions, flags drift
./scripts/bump-version.sh X.Y.Z       # bump every declared file, then audit
```

The script needs `jq` and `yq`.

The script doesn't update the OpenCode pins. Change `#vOLD` to `#vX.Y.Z` in both of these by hand:

- `.opencode/INSTALL.md`
- `docs/README.opencode.md`

Review the audit output. It always lists the two OpenCode pins as undeclared, which is expected. If it flags any other file that holds the version, add it to `files` in `.version-bump.json`, or to `audit.exclude` if it shouldn't be bumped.

The notes and the bump can go in one PR into `dev`, or the notes can go in a PR and the bump can be committed straight to `dev` (`chore: bump version to X.Y.Z`). Ask Jesse which he wants.

## 3. Test

Run the plugin tests (see [testing.md](testing.md)). Things that trip up local runs on Jesse's Mac:

- `yq` and graphviz have to be installed.
- Run `npm ci` in `tests/brainstorm-server` first.
- Run the Hermes tests with `uv run --with pytest`.
- Put `/opt/homebrew/bin` first on `PATH`. The mise node shim breaks OpenCode tests that override `HOME`.
- `tests/codex/test-package-codex-plugin.sh` packages from `HEAD`, so it fails until the version bump is committed.

## 4. Release PR from `dev` into `main`

Open the PR from `dev` into `main` as a draft, titled `Release vX.Y.Z: <two or three headline changes>`.

- Fill in the whole PR template.
- **Leave "Human-authored summary" for Jesse.** An agent must not write it.
- Summarize what's in the release, grouped like the notes, and point to the `RELEASE-NOTES.md` section for the full notes.
- **List the issues the release closes, one `Fixes #N` per line.** Fixes merged into `dev` with "Fixes #N" don't close their issues, because GitHub only acts on that keyword for the default branch. The release PR closes them when it merges.

Jesse or Drew (@arittr) squash-merges it.

## 5. After the merge

1. **Merge `main` back into `dev`** with a merge commit, and push `dev`:

   ```bash
   git checkout dev && git pull
   git fetch origin
   git merge --no-ff origin/main -m "Merge main back into dev after the vX.Y.Z release"
   git push origin dev
   ```

2. **Tag `main`'s squash commit** with an annotated tag, and push it:

   ```bash
   git tag -a vX.Y.Z -m "Release vX.Y.Z" <squash-commit-sha>
   git push origin vX.Y.Z
   ```

3. **Create the GitHub release** titled `vX.Y.Z`. The body is the version's `RELEASE-NOTES.md` section without its `##` heading. There are no assets.

   ```bash
   gh release create vX.Y.Z --title "vX.Y.Z" --notes-file <notes-section-file>
   ```

4. **Bump the marketplace.** In [obra/superpowers-marketplace](https://github.com/obra/superpowers-marketplace), set the superpowers entry's `version` in `.claude-plugin/marketplace.json` to `X.Y.Z`. Commit it directly to `main` as `Update superpowers to vX.Y.Z` and push. There's no local checkout, so clone it to a temp directory. This step gets forgotten: the marketplace sat at 6.3.0 through two releases.

5. **The Codex package.** Drew owns uploading Superpowers to the OpenAI plugin marketplace. Run `scripts/package-codex-plugin.sh` from a clean checkout of `main`, never `dev`. It writes `dist/superpowers-X.Y.Z.zip`.

## 6. Verify

- `git ls-remote --tags origin vX.Y.Z` shows the tag.
- `gh release view vX.Y.Z` shows the right notes, and the release is marked Latest.
- `./scripts/bump-version.sh --check` reports `X.Y.Z` everywhere on `main` and `dev`.
- The marketplace's `marketplace.json` lists `X.Y.Z`.
- The issues listed in the release PR are closed.

## Never

- Delete, move, or force-push a tag. If a release is broken, fix it and ship a patch release.
- Use a lightweight tag.
- Open the release PR against anything but `main`, or a feature PR against anything but `dev`.
