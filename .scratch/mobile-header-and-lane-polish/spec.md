# Mobile header and swim-lane polish

Feedback from using the deployed app on a phone and on desktop web,
2026-12-15.

1. **The board draws under the phone's status bar.** Nothing in the app
   uses `SafeArea`, so the header sits behind the clock and battery icons.
   Ticket 01.
2. **The header is crowded and too tall, worst on a phone.** On a narrow
   screen it stacks the app name, the View menu, the breadcrumb, the "Show
   items active" date range, a full-width search field and the actions
   before the tabs. Decided: the header can collapse to one narrow row of
   icons, and does so by default on a phone. The date range moves into the
   Filters dialog. The filter icon shows a dot while it's set, so it can't
   hide items unnoticed the way the Overview rule did (see
   board-usability-feedback ticket 01). On a phone, search is an icon that
   opens the field when tapped. The app name leaves the phone layout.
   Ticket 02.
3. **The status header row (To Do, Doing, Done) has too much padding** on
   both phone and web. Ticket 03.
4. **The lane title column is too wide on a phone**, about 40% of the
   screen at a fixed 160px. It narrows on small screens. Ticket 04.
5. **No vertical separator** between the lane titles and the status
   columns. Ticket 05.
6. **To Do and Done items missing from lanes and the Hierarchy.** Already
   fixed by board-usability-feedback ticket 01, but that branch was never
   merged, so the deployed app doesn't have it. This branch is stacked on
   it and merges after it.
