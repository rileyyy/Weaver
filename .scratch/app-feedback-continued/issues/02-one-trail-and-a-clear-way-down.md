# 02: One trail, and a clear way down a level

**What to build:** The header shows one breadcrumb trail. The View menu is
an icon button before it; the View's name is the trail's first crumb and
appears nowhere else. After the last crumb, a "›" button opens a menu of
what's one level down, under a heading: the Spaces when at a View's top,
otherwise the lanes. Picking one goes down exactly one level. The
collapsed header follows the same rules.

**Status:** done

- [x] View menu is an icon button; the View's name shows once
- [x] "›" menu lists Spaces at a View's top, lanes below that, with a heading
- [x] Picking a Space or lane goes down one level
- [x] Collapsed and expanded header both work this way
- [x] Widget and view-model tests

## Comments

**2026-12-15, on implementation:**

- A View of one Space starts its trail at the Space, so its name would
  otherwise show nowhere: there the View button shows the name beside its
  icon. It's still the only place the name appears.
- On a phone the expanded header puts the actions on the first row and the
  trail (led by the View button) on the second.
