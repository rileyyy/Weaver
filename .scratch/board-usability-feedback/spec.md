# Board usability feedback (first deployment)

Feedback from using the deployed app on desktop web, 2026-11-18.

1. **Sub-items missing from Swim Lanes and the Hierarchy.** Drilling from
   Overview into a Space and then a Project showed only the lane's
   children in a Doing status. To Do and Done children never appeared, and
   an undated Task under Mealie was missing from the Hierarchy. The cause
   was Overview's rule (only Doing or dated items), which followed every
   drill-down and could only be seen inside the Filters dialog. Decided:
   Overview shows everything. The rule stays as an opt-in filter for saved
   Views. Ticket 01.
2. **No obvious way to add a child to a lane.** Each swim-lane cell gets a
   "+" in its bottom-right corner that turns into a text field. Enter
   creates an item under the lane's item, in that column's status. The
   floating "+" stays for top-level items. Ticket 02.
3. **The Backlog tab reads as a worse Hierarchy.** Hide it for now; keep
   the code so it can come back. Ticket 03.
