# 01: Respect the phone's safe area

**What to build:** The board keeps its content out of the status bar,
notch and home indicator. The header's background still runs to the top
edge so the status bar sits on the header's color, not a gap.

**Status:** done

- [x] Header content starts below the status bar on a phone
- [x] Nothing on the board sits under a notch or home indicator in landscape
- [x] Widget test with a top padding in `MediaQuery`
- [ ] Checked on a real phone
  - Not checked on a device yet: needs a deploy.
