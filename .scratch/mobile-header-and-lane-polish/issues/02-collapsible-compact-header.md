# 02: A collapsible, compact header

**What to build:**

- A collapse button in the header. Collapsed, the header is one narrow row:
  the current scope's title (still the drill-down menu), then icons for
  search, Filters, a menu for the layout tabs, and expand. Expanded is the
  header as it is now, minus what moves below.
- Collapsed by default on a phone and expanded on a wider screen. The
  choice lasts for the session; it isn't saved.
- "Show items active" from/to moves into the Filters dialog. The filter
  icon shows a dot while a date range is set.
- On a phone, search is an icon. Tapping it shows the field in place of the
  row's other content, focused, with a close button that clears it. A
  search in effect keeps the field open, so it can't be hidden by accident.
- The phone layout drops the centered "Weaver" title row.

**Status:** done

- [x] Collapse and expand buttons; collapsed is a single row
- [x] Collapsed by default under the phone breakpoint, expanded above it
- [x] Date range in the Filters dialog; dot on the filter icon while set
- [x] Phone search opens from an icon and keeps a search in effect visible
- [x] Phone layout has no title row
- [x] Widget tests for the header in both states and both widths
- [ ] Checked on a real phone
  - Not checked on a device yet: needs a deploy.

## Comments

**2026-12-15, on implementation:**

- The collapsed row also has an up arrow to the parent scope when there
  is one, since the breadcrumb is hidden there. Admin and Sign out are left
  out of it; they're one tap away under expand.
- The tab bar is hidden while collapsed; a menu icon switches tabs and
  its tooltip names the open tab.
- Only the date range marks the Filters button. Status, tag and Space
  filters also hide items but are part of what a View is, so there's no
  clear "off" state to compare against. Worth revisiting if they cause the
  same confusion.
