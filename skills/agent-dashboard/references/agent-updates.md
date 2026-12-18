# Reporting to the status page

Paste this into each agent's task, with the placeholders filled in.

---

The project's status page is artifact `<slug>`. Your document is `<status/aN>`;
write only that one, plus new `log/` entries. Field meanings: see the
agent-dashboard skill's `references/data.md`.

- After every finished step, update your document: `state`, `now`, `needs`,
  `steps`, `targets`, `branches`, `updated_at`. Add one `log/<timestamp>-<aN>`
  entry saying what happened.
- If you are blocked or need something from the owner, say so in `needs` and set
  `state` to `blocked` right away; don't wait for the step to finish.
- Read your document (`db_get`) right before writing and pass its version as
  `ifVersion`. If the write is refused, read again and resend.
- Send one `db_write` at a time.
- Plain language. Counts with denominators (22 of 30), never a bare percentage.
  Set `preliminary: true` on numbers nobody else has recounted.
- Correct wrong numbers openly in the log, and fix them in your document.

The coordinator updates `status/plan` whenever a result or phase changes.
