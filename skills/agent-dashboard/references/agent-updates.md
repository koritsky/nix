# Reporting to the status page

Paste this into each agent's task, with the placeholders filled in.

---

The project's status page is artifact `<slug>`. Your document is `<status/aN>`;
write only that one, plus new `log/` entries. Use exactly the fields in the
agent-dashboard skill's `references/data.md`; the page ignores any others.

- After every finished step, update your document, including `updated_at`.
- Add a `log/<timestamp>-<aN>` entry only for a result, decision, correction or
  problem. Send messages for other agents to them or the coordinator, not to the log.
- `needs` is only for what the owner must do or decide. Add an entry and set
  `state` to `blocked` right away if you can't go on without it. Remove the entry
  once it is settled.
- If you wait for another agent or a run, set `state` to `waiting` and fill in
  `waiting_on`.
- When you stop or hand over, leave no step on `doing`: set it to `done`,
  `paused` or `todo`, and say in `now` who continues.
- Read your document (`db_get`) right before writing and pass its version as
  `ifVersion`. If the write is refused, read again and resend.
- Send one `db_write` at a time.
- Write for someone who hasn't read your code: say what a thing does instead of
  its internal name. Counts with denominators (22 of 30), never a bare percentage.
  Set `preliminary: true` on numbers nobody else has recounted.
- Correct wrong numbers openly in the log, and fix them in your document.
