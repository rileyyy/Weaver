# 02: Add a work item from a swim-lane cell

**What to build:** A "+" in the bottom-right corner of every swim-lane
cell. Tapping it shows a text field in that cell; Enter creates a work
item titled with the text, under the lane's item and in the cell's status,
and Escape (or an empty field) cancels. The floating "+" stays for
top-level items. It works in a View spanning several Spaces too, creating
in the lane's own Space.

**Status:** ready-for-agent

- [ ] Each cell has a "+" that opens an inline title field
- [ ] Enter creates the item with the lane as parent and the column's status; the board shows it
- [ ] Escape or an empty title cancels without creating anything
- [ ] Works on a board showing several Spaces
- [ ] View-model and widget tests
