# Phone swim-lane cards

Feedback from using the deployed app on a phone, 2026-12-15, after the
mobile header work.

1. **Cards are too narrow to be useful on a phone, in either orientation.**
   Two cards share a 240px column, leaving each about 100px. Decided: on a
   phone each column shows one card per row. A phone is a screen whose
   shorter side is under 600px, so landscape counts too (about 844px wide,
   above the 760px layout breakpoint). Ticket 01.
2. **Cards should be short and wide ("hotdog") on a phone.** The phone card
   drops the assignee avatar, tags and date line, and puts the trophy and
   item number on their own row above two lines of title. Assigning,
   tagging and dates stay in the item's details. Ticket 02.
3. **The trophy isn't aligned with the text beside it**, on every screen.
   Ticket 03.
