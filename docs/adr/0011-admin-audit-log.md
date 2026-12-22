# 11. An append-only audit log of admin actions

Status: accepted (2026-12-22)

## Context

Admins create, rename, demote, deactivate and delete accounts, issue and
revoke agents' API keys, reshape each Space's statuses, priorities, Types
and custom fields, change server settings and undo agent runs. Work item
history ([ADR-0005](0005-change-history.md)) records what those actions do
to work items, and Space history records a Space's own name and settings,
but nothing records the admin action itself: who reset whose password, who
issued a key, who deleted a status.

## Decision

- **Every admin write appends an audit log entry**: each operation behind
  `IAdminAuthorizer` that changes something. Reads and lists don't. A write
  that changes nothing (renaming to the same name, revoking a revoked key)
  records nothing.
- **Each entry records** when, the admin (id and username), a stable action
  code (`user.passwordReset`, `status.reordered`, …), the target (type, id
  and name) and a small JSON details object, usually `{ before, after }`.
- **Never a secret.** Passwords, password hashes, API key plaintext and key
  hashes never go into an entry; a password reset records only that it
  happened, a key only its id, label and scope.
- **Same save as the change.** Entries are added to the context before the
  action's `SaveChanges` (inside its transaction where it has one), so a
  refused or failed action leaves no entry.
- **The authorizer names the admin.** `EnsureAdminAsync` returns the
  `AdminActor` it checked, and the recorder only takes one, so an entry
  can't name someone who wasn't checked, and the username needs no second
  read.
- **Names are snapshots, with no foreign keys.** The admin's and target's
  names are copied in, so an entry reads the same after either is renamed or
  deleted, and an admin's own trail never stops their account being deleted
  (unlike work item history's `Restrict` keys).
- **Append-only and admin-only.** `GET /api/admin/audit-log` lists entries
  newest first, paged by offset, filterable by admin and action. There is no
  endpoint or MCP tool that changes or removes an entry.

## Consequences

- A new admin write must record an entry as well as call `IAdminAuthorizer`,
  with its own action code in `AdminAuditAction`. Codes are stored, so they
  are never renamed.
- The log grows without limit, like history. Pruning can be decided once it
  matters.
- Agents can't be admins, so the log never needs an API key or actor label.
