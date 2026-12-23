# Database layout

These are exactly the fields [template.html](template.html) reads. Change both
together. Boards whose `status/plan` has no `schema` field were built before this
layout: keep the field names their documents already use.

One document per writer, so agents never write the same document. Leave out
empty lists; the page hides sections without data.

States:

- phases, steps, next, targets, prs, videos: `done`, `doing`, `todo`, `paused`, `blocked`, `missed`
- agents: `working`, `waiting` (on another agent or a run), `blocked` (on the owner), `paused`, `done`
- the board: `active`, `paused`, `done`

## `status/plan` (written by the coordinator)

| Field | Meaning |
|---|---|
| `schema` | `2` |
| `title` | Project name |
| `headline` | The most important result or change, one sentence |
| `state`, `state_since`, `state_note` | State of the board, ISO time, why. While `paused`, the page shows active items as paused |
| `needs[]` | `{text, blocks, since, url}`: what the owner must do or decide, what it holds up, ISO time |
| `phases[]` | `{title, state, who}` in order |
| `results[]` | One group per test set: `{title, how, best_label, baseline_label, rows[]}` |
| `results[].rows[]` | `{name, what, n, best, baseline, target, preliminary}`; the numbers are counts out of `n` |
| `next[]` | `{text, state, who, when}` |
| `found[]` | `{title, text, so_what, preliminary, chart}`, most important first |
| `found[].chart` | `{title, x, xs[], ymax, series[]: {name, ys[]}}`, at most 2 series, counts out of `ymax` |
| `words[]` | `{term, meaning}` for every internal name used on the page |
| `prs[]` | Optional, in merge order: `{title, url, note, who, base, state, word}`; `word` replaces the state's name, such as "Draft open" |
| `videos[]` | Optional: `{title, note, items[]: {title, src, poster, state, word, text}}`; `src` is a file published with the page |
| `note` | Anything else, short |
| `updated_at` | ISO time of the last write |

## `status/a1` .. `status/aN` (one per agent, written by that agent)

| Field | Meaning |
|---|---|
| `name`, `host` | Who it is and where it runs |
| `state` | See above |
| `now` | What it is doing, one sentence |
| `needs[]` | `{text, blocks, since, url}`: only what the owner must do or decide |
| `waiting_on` | Which agent or run it waits for |
| `steps[]` | `{text, state, note}` |
| `targets[]` | `{name, value, target, state, preliminary}` |
| `branches[]` | `{name, url}` |
| `updated_at` | ISO time of the last write |

## `log/<timestamp>-<who>` (append-only, one document per event)

| Field | Meaning |
|---|---|
| `at` | ISO time |
| `who` | `plan` or the agent's id (`a1`, ...) |
| `kind` | `Result`, `Decision`, `Correction` or `Problem` |
| `text` | What happened, one or two sentences |
| `url` | Optional link (commit, PR, run) |

Use a sortable timestamp in the id, such as `20261218T143005Z-a2`.
