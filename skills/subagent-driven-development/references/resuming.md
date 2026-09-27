# Resuming From an Existing Ledger

Part of superpowers:subagent-driven-development. This plan's workspace
already has a ledger at `<workspace>/progress.md`.

If the ledger's first line names your plan file, tasks with a `Task <N>:
complete` line are DONE — do not re-dispatch them; resume at the first
task without one. A task whose last line is a fix round is mid-loop:
resume the loop at the next round. When every task has a completion line,
the work left is the Final Review: resume there (a `Checkpoint: before
final review` line says the context was shed for it; its absence changes
nothing). A ledger whose first line names a
different plan file — or a stray ledger at the old flat path
`.superpowers/sdd/progress.md` — is another plan's progress: leave it in
place and start your own, fresh.

A `Checkpoint:` line is not progress. It records where you shed context;
the completion lines alone decide which tasks are done.
