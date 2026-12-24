import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/long_page.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps a screen inside the safe area and at phone width on tablets. It
/// scrolls when the text is too large to fit, and otherwise spreads its
/// [children] over the whole height.
class PageBody extends StatelessWidget {
  const new({
    required this.children,
    this.footer,
    this.footerGap = 10,
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 24),
    this.arrives = true,
    this.hasArrow = true,
    super.key,
  });

  /// Shown from top to bottom. A [PageGap] pushes the rest down.
  final List<Widget> children;

  /// The main button, which stays in sight below a page that scrolls.
  final Widget? footer;
  final double footerGap;
  final EdgeInsets padding;

  /// Whether the parts come in one after another. A page with its own show
  /// turns this off.
  final bool arrives;

  /// Whether an arrow shows when there is more below. A page turns this off
  /// until the rest of it can be seen.
  final bool hasArrow;

  static const _step = Duration(milliseconds: 28);

  List<Widget> get _parts {
    var place = 0;
    return [
      for (final child in children)
        if (!arrives || child is PageGap || child is SizedBox)
          child
        else
          Entrance(delay: _step * place++, child: child),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final parts = _parts;
    return Scaffold(
      body: Ground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limits) => LongPage(
                    hasArrow: hasArrow,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: maxContentWidth,
                          minHeight: limits.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Padding(
                            padding: footer == null
                                ? padding
                                : padding.copyWith(bottom: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: parts,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (footer case final footer?)
                Container(
                  constraints: const BoxConstraints(maxWidth: maxContentWidth),
                  padding: padding.copyWith(top: footerGap),
                  width: double.infinity,
                  child: arrives
                      ? Entrance(
                          delay: _step * parts.whereType<Entrance>().length,
                          child: footer,
                        )
                      : footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Free space between parts of a [PageBody]. The [least] of it stays when the
/// page has to scroll.
class PageGap extends StatelessWidget {
  const new({this.flex = 1, this.least = 24, super.key});

  final int flex;
  final double least;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: SizedBox(height: least),
  );
}
