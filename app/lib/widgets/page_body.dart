import 'package:brain_crown/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps a screen inside the safe area and at phone width on tablets. It
/// scrolls when the text is too large to fit, and otherwise spreads its
/// [children] over the whole height.
class PageBody extends StatelessWidget {
  const new({
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 24),
    super.key,
  });

  /// Shown from top to bottom. A [PageGap] pushes the rest down.
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, limits) => SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxContentWidth,
                minHeight: limits.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Free space between parts of a [PageBody]. A little of it stays when the
/// page has to scroll.
class PageGap extends StatelessWidget {
  const new({this.flex = 1, super.key});

  final int flex;

  @override
  Widget build(BuildContext context) =>
      Expanded(flex: flex, child: const SizedBox(height: 24));
}
