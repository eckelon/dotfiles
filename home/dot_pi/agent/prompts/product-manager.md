---
description: Product-tracker stack for a particular board tool. The product-manager skill is tracker-agnostic — this file is the mechanics for ONE option (GitHub Issues in the example below); if the user keeps their project on Trello, another tool, or another skill, use that tool's prompt or conventions instead and keep only the DoR + markdown-mirror contract.
argument-hint: <task>
---

# PRODUCT-TRACKER (GitHub Issues flavor) ${1:-a product backlog task} ${@:2}

Load for product-manager backlog work. The **practice** (brain-dump → DoR → board → user prioritizes → Ready) lives in the `product-manager` skill. This file is a **stack** for a specific board: it shows the mechanic for **GitHub Issues**. The user's board may live anywhere (Trello, a markdown list, another skill) — read the skill's generic rules and adapt the concrete steps below to wherever the project actually tracks work.

## The board = GitHub Issues of the project repo

Every feature is a GitHub **Issue** in the project repo. A GitHub **Project**
(numbered) renders those issues as a Kanban board the user sees in the web
UI. The issue body carries the DoR.

Columns (statuses) = the project's status field on each issue:

- `Ideas`   — brain-dump, no filtering yet
- `Prepping`— the DoR is being filled; NOT buildable
- `Ready`   — DoR complete; waiting for the user to prioritize
- `Done`    — taken, built, verified, closed

The user prioritizes by reordering / dragging `Ready` cards; the PM never
reorders by taste.

## DoR issue template (paste into every feature issue body)

Copy this exact shape into the issue body. A Ready issue has **every** field
filled; any blank → reopen as `Prepping`.

```markdown
## DoR — <feature title>

- **Title + one line:** <what it does, product words, no jargon>
- **Success metric:** <one measurable number, target, how it is observed>
- **Announcement blog post:** <3-6 sentences in the user's words>
- **Who it's for:** <target user>
- **Who it's NOT for / non-goals:** <explicitly excluded>
- **Mockups:** <link to docs/product/mockups/<feature>/ or "none, CLI-only">
- **Edge cases mined:** <the "what if" set: chain/rule/state>
- **T-shirt:** <S | M | L | XL>
- **Decision link:** <issue/thread/user-ask where this came from>
```

Name the issue `feature: <short>` so the board reads as a feature list, not a
bug triage.

## The markdown mirror (docs/product/)

The permanent record lives in the repo (markdown survives; the live board is
the UI). Every PM round, keep these in sync:

```
docs/product/
  ideas.md          # raw brain-dump inbox (Ideas column mirror)
  board.md          # current state by status, with one line per card
  mockups/
    <feature>/      # one plain-HTML structure mockup per screen
      screen.html
```

- `board.md` mirrors the GitHub board: one line per card in each column,
  `[ ]` checkbox for pending DoR fields on `Prepping` cards.
- `ideas.md`: newest at top; PM moves an idea to `board.md` as `Prepping`
  when it starts building the DoR.

## Mockup rule (structure, not design)

Mockups live under `docs/product/mockups/<feature>/` as **plain HTML** — no
CSS design, no design tokens, no brand. They show the screen shape: what is
on the page, what fields/actions, what happens on click. The ux-ui-architect
turns that into a visual design; the architect turns it into a spec.

Simple structure example:

```html
<!doctype html><html lang=en><head><meta charset=utf-8><title>plan</title></head>
<body>
  <h1>plan page</h1>
  <form>
    <label>exercise <select><option>squat</option></select></label>
    <label>sets <input type=number value=5></label>
    <button>save</button>
  </form>
  <p>click save → posts to /log → back to today</p>
</body></html>
```

## DoR polish gates (run before marking a card Ready)

- [ ] Every DoR field non-empty (gate 1)
- [ ] Non-goals present (gate 2)
- [ ] Success metric is a number + unit (gate 3)
- [ ] Mockup (if UI) is structure-only, no design (gate 4). CLI-only: "none"
- [ ] no source, no design, no architecture touched (gate 5)
- [ ] docs/product mirror + GitHub Issues agree (gate 6)

Everything in English.
