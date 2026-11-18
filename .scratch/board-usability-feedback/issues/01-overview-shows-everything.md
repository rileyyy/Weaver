# 01: Overview shows everything

**What to build:** Overview stops applying the scheduled-or-in-progress
rule, so it shows every item in every Space (old Done items still hidden),
and drilling in from it shows each lane's children whatever their status
or dates. The rule stays as a filter anyone can turn on and save in their
own View.

**Status:** ready-for-agent

- [ ] `View.Overview()` no longer sets `ScheduledOrInProgressOnly`
- [ ] Glossary, ADR-0006, architecture doc and MCP tool descriptions say what Overview now shows
- [ ] Tests updated to the new Overview, with the commit saying the change is intended
