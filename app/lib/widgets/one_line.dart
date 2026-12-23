import 'package:flutter/widgets.dart';

/// Words on a single line, drawn smaller when there is no room. It keeps
/// large text sizes from breaking a word in the middle.
class OneLine extends StatelessWidget {
  const new(
    this.words, {
    this.style,
    this.alignment = Alignment.centerLeft,
    super.key,
  });

  final String words;
  final TextStyle? style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(words, style: style),
  );
}
