import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/long_page.dart';
import 'package:brain_crown/widgets/one_line.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:material_ui/material_ui.dart';

/// A page with a title and a back arrow, which scrolls when it is long.
class SimplePage extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.spacing = 0,
    super.key,
  });

  final String title;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: OneLine(title, style: Theme.of(context).textTheme.titleLarge),
      backgroundColor: Palette.deepBoard,
      shape: const Border(bottom: BorderSide(color: Palette.metal, width: 4)),
      scrolledUnderElevation: 0,
    ),
    body: Ground(
      child: SafeArea(
        top: false,
        child: LongPage(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing,
                children: children,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A panel behind some content.
class InfoCard extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palette.card,
      border: Border.all(color: Palette.text.withValues(alpha: 0.35), width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(padding: padding, child: child),
  );
}
