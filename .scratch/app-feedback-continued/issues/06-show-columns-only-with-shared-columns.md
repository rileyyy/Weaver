# 06: "Show columns" only when the Spaces share columns

**What to build:** When the shown Spaces don't all have the same statuses
(by name, in order), the Filters dialog's "Show columns" chips are
disabled, with a short note saying why. With one Space, or Spaces whose
statuses match, it works as now.

**Status:** done

- [x] Disabled with a note when the shown Spaces' statuses differ
- [x] Enabled for one Space or matching Spaces
- [x] Tests

## Comments

**2026-12-15, on implementation:**

- Columns already hidden are kept but not applied while the shown Spaces
  differ: applying them would hide columns the greyed-out control can't
  bring back, and clearing them would lose the choice after a glance at
  another Space.
- Open idea: while Spaces share columns, the chips are still one per
  Space's status ("To Do (Home)", "To Do (Village)"). One chip per column
  name, hiding it in every Space, may fit "Show columns" better.
