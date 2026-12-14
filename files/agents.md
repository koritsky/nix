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
