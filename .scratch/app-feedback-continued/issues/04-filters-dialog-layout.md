# 04: Filters dialog layout

**What to build:** Every Filters section has its title on its own row, a
little larger than now, with its options below. Sections have even
spacing on web and phone. On a phone the dialog's content scrolls, so
"Done items" and "Sort by" can always be reached.

**Status:** done

- [x] Titles on their own row, slightly larger, options below
- [x] Even vertical spacing between and within sections
- [x] The dialog scrolls when its content is taller than the screen
- [x] Widget tests at phone and desktop sizes

## Comments

**2026-12-15, on implementation:**

- The uneven padding was the web's desktop defaults: shrink-wrapped tap
  targets and compact density let wrapped chip rows touch while other
  sections kept their padding. The dialog now uses one density everywhere.
- The Spaces and Tags sections are left out when there's nothing to choose,
  rather than leaving an empty gap.
