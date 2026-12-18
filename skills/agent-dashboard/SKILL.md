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
- levels or metrics, with the baseline and target for each, and how they are measured

## Build

1. Read the claude-artifacts `guide` (pages and design topics) and
   `describe_capabilities` for the page's database, before writing the page.
2. Lay out the database as in [references/data.md](references/data.md).
3. Write the page with these sections, top to bottom:
   1. **Headline**: the most important result in one sentence, and when it was updated.
   2. **Phases** on a horizontal scale: done, doing, to do, and who does them.
   3. **Results per level**: bars for our best version against the baseline, with a
      target mark and a note on how it was measured.
   4. **What's next**: doing, to do, done, each with an expected time.
   5. **What we found**: short title plus 1-3 sentences, most important first.
   6. **Agents**: what each does now, where it runs, what it needs from the owner,
      its steps with notes, measured values against targets, branch links.
   7. **Events**, newest first, filterable by agent.
4. Design: plain and calm, light and dark mode, readable on a phone, one accent
   colour. State in words, not only colour. No decorative charts. Section tabs on
   top; sections collapse on the page.
5. Publish, fill the database with the current state, and check the page in light
   and dark mode.
6. Put [references/agent-updates.md](references/agent-updates.md) into every
   agent's task, with the artifact's slug and that agent's document path filled in.
7. Give the owner the link.

## Content rules

- Plain language: explain internal names and abbreviations, or avoid them.
- Counts with denominators (22 of 30), never a bare percentage.
- Mark numbers as preliminary until someone else has recounted them.
- State corrections openly; remove outdated findings.
- Only agents with the claude-artifacts tools (Claude Code) can write. For others,
  the coordinator writes their documents from what they report.
