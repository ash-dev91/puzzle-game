import 'dart:ui';

import 'package:brain_crown/drawing/outline.dart';

/// The edge of the brain, seen from the side. It fills the drawing plane from
/// 22 to 384 across and from 14 to 260 down.
final Path brainOutline = outline(
  'M70 200C30 190 25 140 60 125C50 80 95 50 130 62C150 25 215 20 235 45 '
  'C275 25 330 50 335 90C380 105 388 165 354 190C356 230 312 250 282 235 '
  'C260 262 215 262 195 240C165 262 120 255 112 228C90 232 72 220 70 200Z',
);

/// What the brain stands on.
final Path brainStem = outline('M212 235c4 20 0 30-6 38h40c-4-14 2-28 6-44z');

/// The folds on the brain.
final Path brainFolds = outline(
  'M128 78c18-6 32 6 22 20M70 160c8 10 22 8 26-2M212 58c-6 14 8 24 22 16 '
  'M268 62c16 0 22 14 10 22M318 104c16 2 22 14 14 24M350 172c6 12-2 22-14 22 '
  'M100 200c8 14 24 12 30 2M246 186c8 12 22 10 28 2',
);
