import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/one_line.dart';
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
      backgroundColor: Palette.background,
      scrolledUnderElevation: 0,
    ),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
  );
}

/// A rounded card behind some content.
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
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(padding: padding, child: child),
  );
}
