import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Words on a single line, drawn smaller when there is no room. It keeps
/// large text sizes from breaking a word in the middle.
class OneLine extends StatelessWidget {
  const new(
    this.words, {
    this.style,
    this.alignment = AlignmentDirectional.centerStart,
    super.key,
  });

  final String words;
  final TextStyle? style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => _Fitted(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(words, style: style),
  );
}

/// A [FittedBox] that asks for the height it will really have. The usual one
/// asks for the height before shrinking, which leaves holes in pages that
/// measure their parts first.
class _Fitted extends FittedBox {
  const new({super.fit, super.alignment, super.child});

  @override
  RenderFittedBox createRenderObject(BuildContext context) => _RenderFitted(
    fit: fit,
    alignment: alignment,
    textDirection: Directionality.maybeOf(context),
    clipBehavior: clipBehavior,
  );
}

class _RenderFitted extends RenderFittedBox {
  new({super.fit, super.alignment, super.textDirection, super.clipBehavior});

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);
}
