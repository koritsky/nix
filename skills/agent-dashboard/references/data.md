# Database layout

One document per writer, so agents never write the same document.

## `status/plan` (written by the coordinator)

| Field | Meaning |
|---|---|
| `headline` | The most important result, one sentence |
| `phases[]` | `{name, state: done\|doing\|todo, who}` in order |
| `levels[]` | `{name, baseline, best, target, unit, preliminary: bool}` |
| `levels_note` | How the levels were measured |
| `next[]` | `{text, state: doing\|todo\|done, who, eta}` |
| `found[]` | `{title, text, preliminary: bool}`, most important first |
| `note` | Anything else the owner should know |
| `updated_at` | ISO time of the last write |

## `status/a1` .. `status/aN` (one per agent, written by that agent)

| Field | Meaning |
|---|---|
| `name`, `host` | Who it is and where it runs |
| `state` | `working`, `waiting`, `blocked` or `done` |
| `now` | What it is doing, one sentence |
| `needs` | What it needs from the owner, or empty |
| `steps[]` | `{text, state: done\|doing\|todo, note}` |
| `targets[]` | `{name, value, target, unit, preliminary: bool}` |
| `branches[]` | `{name, url}` |
| `updated_at` | ISO time of the last write |

## `log/<timestamp>-<who>` (append-only, one document per event)

| Field | Meaning |
|---|---|
| `at` | ISO time |
| `who` | `plan` or the agent's id (`a1`, ...) |
| `text` | What happened, one or two sentences |
| `url` | Optional link (commit, PR, run) |

Use a sortable timestamp in the id, such as `20261218T143005Z-a2`.
