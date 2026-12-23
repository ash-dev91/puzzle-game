/// The four areas of the brain.
enum Area {
  /// Balance the scales.
  logic('logic'),

  /// Find the missing number.
  calculation('calc'),

  /// Repeat the shapes.
  memory('memory'),

  /// Count what flies past.
  visual('visual');

  new(this.key);

  /// The short name used in question keys and saved data. Never change it.
  final String key;

  /// The area whose [Area.key] is [key].
  static Area fromKey(String key) =>
      values.firstWhere((area) => area.key == key);
}

/// The easiest difficulty step.
const int firstStep = 1;

/// The hardest difficulty step.
const int lastStep = 12;
