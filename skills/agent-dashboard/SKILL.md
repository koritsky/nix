---
name: agent-dashboard
description: Build a live status page (a private claude.ai artifact) for a project run by several AI agents and a coordinator, so its owner sees in 10 seconds where things stand, what comes next and what was learned. Use when asked for a dashboard, status page or overview of agents working on a project, or to set up how agents report progress to one.
---

# Agent dashboard

A private claude.ai artifact whose content lives in the artifact's database. The
page subscribes to it and updates live, without a reload or republish. Agents
write to the database; nobody edits the HTML to change content.

## Inputs

Collect these before building. Ask for whatever is missing; don't guess:

- goal of the project, in one sentence
- phases, and who does each
- agents: name, host, task
- test sets and metrics: what each one tests, how it is measured, baseline and target

## Build

1. Read the claude-artifacts `guide` (pages topic) and `describe_capabilities` for
   the page's database.
2. Copy [references/template.html](references/template.html) and set its `<title>`.
   Publish it as a private artifact, then declare the database with
   `declare_capabilities`: `{db: {rules: [{path: "", read: "view", write: "admin"}]}}`.
   Everything else on the page comes from the database, so don't put project
   content in the HTML.
3. Fill the database with the current state, using exactly the fields in
   [references/data.md](references/data.md). Pull requests and videos are optional.
4. Check the page in light and dark mode and at phone width. Every value you wrote
   must show up.
5. Put [references/agent-updates.md](references/agent-updates.md) into every
   agent's task, with the artifact's slug and that agent's document path filled in.
6. Give the owner the link.

If a project needs something the template lacks, add it to the page and its fields
to the database, and tell the owner, so that the template can get it too.

## Keep it current (coordinator)

- Update `status/plan` whenever a result, phase or decision changes. The page shows
  the age of the summary separately from the agents' reports.
- **Pause:** set `state` to `paused` with the reason, and put what is needed to go on
  in `needs`.
- **Handover:** close the old agent's document, and check that no step is left active.
- **Finish:** set `state` to `done`, put the outcome in the headline, and empty `needs`.
- **Owner's comments:** if the owner asks what something means, reply and also fix the
  text or add the term to `words`, so that the question doesn't come up again.

## Content rules

- Headline: one sentence. At most 5 current findings, each 1-3 sentences, with
  `so_what` saying what it means for the next decision. Remove outdated ones.
- Plain language: write for someone who hasn't read the code. Say what a thing does;
  define every internal name you can't avoid in `words`, and every level or test in
  its row's `what`.
- Results: one group per test set. Never mix test sets in a group, and name what
  both bars show.
- Add a `chart` when a finding compares three or more measured points.
- Counts with denominators (22 of 30), never a bare percentage.
- Mark numbers as preliminary until someone else has recounted them.
- State corrections openly.
- Only agents with the claude-artifacts tools (Claude Code) can write. For others,
  the coordinator writes their documents from what they report.
