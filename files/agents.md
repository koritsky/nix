# Code

## Do

- Aim for the cleanest, tightest design that solves the problem.
- Make implicit state machines explicit.
- Use native library APIs instead of custom helpers.
- Keep README updates concise and minimal.
- Run the existing tests and checks that cover what you changed.
- Put generated assets (datasets, renders, large outputs) in
  /nasa/team-space/nikita/, on the machines where it exists.
- Clean up after yourself: delete files you generated (scratch scripts, logs,
  temporary outputs) once you no longer need them.

## Don't

- Over-abstract.
- Over-comment.
- Introduce superfluous structures or single- or few-use helpers.
- Add new tests unless asked.

# Commits and pull requests

- Follow the Conventional Commits specification.
- Add a mermaid diagram to the PR description when it makes the change clearer.

# JUPITER cluster (`ssh jupiter`)

- Connect only through the shared connection. If `ssh -O check jupiter` fails,
  ask me to log in; never attempt fresh logins.
- Query only my own jobs (`squeue --me`, `squeue -j <id>`), at most once a
  minute with jitter. Double the wait on errors, and give every watcher a deadline.
- Never loop `squeue --start`, `scontrol update` or cluster-wide
  `squeue`/`sinfo`. Use `sacct` for outcomes and history.
- If `sbatch` fails, fix the cause before resubmitting. If the job limit is
  full, wait for a free slot, then submit once.
- Chain jobs with `--dependency=afterany:<id>` instead of waiting loops. Check
  `squeue --me` for an existing successor before submitting one.
- Nodes are billed even when idle: `scancel` my jobs that are no longer needed,
  and remove watchers when done.
- Full rules: https://apps.fz-juelich.de/jsc/hps/jupiter/batchsystem.html#querying-and-monitoring-the-batch-system
