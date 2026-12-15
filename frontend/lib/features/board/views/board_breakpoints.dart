import 'dart:ui';

/// Below this width the board uses its phone layout: a stacked header that
/// starts collapsed, narrower lane titles, and swim-lane status columns
/// that scroll sideways with the lane titles pinned.
const double narrowLayoutBreakpoint = 760;

/// A screen whose shorter side is under this is a phone, in either
/// orientation. Width alone misses a landscape phone, which is wider than
/// [narrowLayoutBreakpoint] but still too small for two cards to a row.
const double phoneShortestSide = 600;

bool isPhoneScreen(Size screen) => screen.shortestSide < phoneShortestSide;
