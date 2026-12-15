# 03: Add work item with the keyboard open

**What to build:** The Add work item dialog works on a phone with the
keyboard open: its content scrolls within the space above the keyboard,
the Swimlane picker's options stay on screen and can be chosen, and the
dialog's actions keep clear of its fields.

**Status:** done

- [x] With the keyboard open, every field can be reached and the Swimlane option chosen
- [x] "Card in an existing swimlane" isn't crowded against Cancel
- [x] Widget test with a keyboard-sized bottom inset

## Comments

**2026-12-15, on implementation:**

- The content scrolls (`AlertDialog(scrollable: true)`) in the space above
  the keyboard, and part of its bottom padding moved to the actions, so
  scrolled content stops 16px clear of Cancel/Create.
- The Swimlane picker is now a select-only `DropdownMenu`. The old
  dropdown took focus, which closed the keyboard, and pinned its menu to
  where the field was when tapped. Not yet tried on a real phone.
