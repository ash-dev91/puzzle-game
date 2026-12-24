import 'dart:async';

import 'package:brain_crown/drawing/blend.dart';
import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls [child] when it is too high. For as long as there is more below, an
/// arrow shows on a shade at the lower edge.
class LongPage extends StatefulWidget {
  const new({
    required this.child,
    this.padding,
    this.hasArrow = true,
    super.key,
  });

  final Widget child;
  final EdgeInsets? padding;

  /// Whether the arrow may show.
  final bool hasArrow;

  @override
  State<LongPage> createState() => _LongPageState();
}

class _LongPageState extends State<LongPage> {
  /// Less than this is only the empty edge of the page.
  static const double _edge = 28;

  final ScrollController _scroll = ScrollController();
  bool _hasMore = false;

  bool get _showsArrow => _hasMore && widget.hasArrow;

  bool _look(ScrollMetrics page) {
    final hasMore = page.extentAfter > _edge;
    if (hasMore != _hasMore) setState(() => _hasMore = hasMore);
    return false;
  }

  void _goOn() {
    final page = _scroll.position;
    final next = (page.pixels + page.viewportDimension * 0.7).clamp(
      0.0,
      page.maxScrollExtent,
    );
    if (lessMotionOf(context)) return page.jumpTo(next);
    unawaited(
      page.animateTo(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shade = (context.isOnWall ? Palette.wall : Palette.deepBoard)
        .withValues(alpha: 0.9);
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (news) => _look(news.metrics),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (news) => _look(news.metrics),
            child: SingleChildScrollView(
              controller: _scroll,
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          // A screen reader finds what is below by itself.
          child: ExcludeSemantics(
            child: AnimatedOpacity(
              opacity: _showsArrow ? 1 : 0,
              duration: const Duration(milliseconds: 160),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // Words behind the arrow step back.
                  IgnorePointer(
                    child: SizedBox(
                      height: 64,
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearBlend(
                            colors: [shade.withValues(alpha: 0), shade],
                          ),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    ignoring: !_showsArrow,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _goOn,
                      child: const _Arrow(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(12, 12, 12, 6),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.paper,
        shape: BoxShape.circle,
        border: Border.fromBorderSide(
          BorderSide(color: Palette.darkMetal, width: 2),
        ),
        boxShadow: [BoxShadow(color: Color(0x55000000), offset: Offset(0, 2))],
      ),
      child: Padding(
        padding: EdgeInsets.all(3),
        child: Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 28,
          color: Palette.background,
        ),
      ),
    ),
  );
}
