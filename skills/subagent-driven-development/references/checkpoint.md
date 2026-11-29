# Context Checkpoint

Part of superpowers:subagent-driven-development. Three tasks have completed
since the last checkpoint, or every task is complete and the final review is
next.

Your own context is the run's scarcest resource: every turn re-reads all of
it, so whatever you carry is paid for again on every later call. Reports and
reviews live in files now, but dispatch prompts, tool results and ledger
writes still accumulate. In real runs controllers reached 650k to 781k
tokens before anything compacted, and were 38 to 40 percent of the whole
run's input bill.

On a plan of four or more tasks, checkpoint after every third task
completion line since the last checkpoint, and once more before the final
whole-branch review. A shorter plan has no checkpoint: keep going.
Checkpoint only at a task boundary: the completion line appended, no fix
round open, no implementer live.

Never checkpoint twice in a row. When the task you just completed is the
plan's last, this checkpoint is the one before the final review: write
`Checkpoint: before final review`. When the ledger's last line is already a
`Checkpoint:` line, the context was just shed: go on.

To checkpoint, append `Checkpoint: after Task <N>` (or `Checkpoint: before
final review`) to the ledger, print the
compaction line on its own, tell your human partner to re-invoke this skill,
and stop:

    /compact Keep the plan path <plan file>, the workspace <workspace>, the
    ledger <workspace>/progress.md, and which tasks are complete. Drop
    dispatch prompts, subagent reports, review findings and diffs: the
    briefs, reports and review files are all on disk.

This is not the check-in or the progress summary SKILL.md's Continuous
execution forbids. You are not asking whether to go on. You are dropping
context the ledger already holds, and Setup's ledger check
([resuming.md](resuming.md)) resumes at the first task without a completion
line, or at the Final Review when every task has one. If your harness has
no compaction command, use its equivalent (a fresh session resumed from the
ledger); if it has none, skip the checkpoint and keep going.
