# 07: Selectable colour schemes

**What to build:** A choice of a few named colour schemes, picked from the
header's menu and remembered on the device. The current look stays the
default.

**Status:** done

- [x] A few schemes to choose from, the current one the default
- [x] Choice remembered on the device
- [x] Tests

## Comments

**2026-12-15, on implementation:**

- Six seeds (Indigo, the old look and default; Teal; Forest; Sunset; Rose;
  Slate), each giving Material's full light and dark schemes, plus
  System / Light / Dark. Picked from a palette button beside Filters in the
  expanded header; each choice applies at once behind the dialog.
- Remembered per device, not per account, so the sign-in screen follows it.
- The swim-lane grid's dark background and white grid lines are fixed by
  design and don't follow the scheme.
