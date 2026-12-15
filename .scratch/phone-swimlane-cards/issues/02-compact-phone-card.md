# 02: A compact card on a phone

**What to build:** On a phone a card shows the trophy and item number (and
any dependency-conflict badge) on the first row, then up to two lines of
title. No assignee avatar, tags or date line. Its height is exactly what
that content needs.

**Status:** done

- [x] Phone card: id row, two-line title, nothing else
- [x] Lane-height maths uses the compact card's height
- [x] Widget tests
- [x] Checked on a real phone
  - Checked on the user's phone, 2026-12-15.

## Comments

**2026-12-15, on implementation:**

- The date line goes too: every card in a lane is the same height, so a
  date row on some cards would make all of them taller.
- `BoardCard.minHeight` now owns both cards' height maths, which used to
  live in `SwimlaneView` beside a comment saying it mirrored the card.
