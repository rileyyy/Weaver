# 01: Overview shows everything

**What to build:** Overview stops applying the scheduled-or-in-progress
rule, so it shows every item in every Space (old Done items still hidden),
and drilling in from it shows each lane's children whatever their status
or dates. The rule stays as a filter anyone can turn on and save in their
own View.

**Status:** done

- [x] `View.Overview()` no longer sets `ScheduledOrInProgressOnly`
- [x] Glossary, ADR-0006, architecture doc and MCP tool descriptions say what Overview now shows
- [x] Tests updated to the new Overview, with the commit saying the change is intended
  - Domain, Application and API unit tests pass. The Postgres integration tests build but weren't run (no Docker on this machine); none of them assert Overview's rule.
