# 02: Add a work item from a swim-lane cell

**What to build:** A "+" in the bottom-right corner of every swim-lane
cell. Tapping it shows a text field in that cell; Enter creates a work
item titled with the text, under the lane's item and in the cell's status,
and Escape (or an empty field) cancels. The floating "+" stays for
top-level items. It works in a View spanning several Spaces too, creating
in the lane's own Space.

**Status:** done

- [x] Each cell has a "+" that opens an inline title field
- [x] Enter creates the item with the lane as parent and the column's status; the board shows it
- [x] Escape or an empty title cancels without creating anything
- [x] Works on a board showing several Spaces
- [x] View-model and widget tests
  - Covered by unit and widget tests only. Nobody has tried it in a browser yet: this machine has no Docker to run the stack.

## Comments

**2026-11-18, on implementation:**

- Enter keeps the field open and empty, so several items can be added in a row. A failed create keeps the text. Leaving the field closes it only when it's empty, so a stray click doesn't lose a typed title.
- A create used to reload the board through the loading state, which swapped the whole board for a spinner. That would have closed the field after every item, so creates now reload in place. The floating "+" benefits too.
- The "+" sits in the bottom-right slot, which the row-height rule always leaves free.
