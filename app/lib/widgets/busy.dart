import 'package:brain_crown/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the player waits for now, such as `Signing in…`, or null.
final busyProvider = NotifierProvider<BusyKeeper, String?>(BusyKeeper.new);

/// Tells the player that something is running.
class BusyKeeper extends Notifier<String?> {
  @override
  String? build() => null;

  /// Shows [words] with a turning circle on every page until [action] ends.
  Future<T> during<T>(String words, Future<T> Function() action) async {
    state = words;
    try {
      return await action();
    } finally {
      state = null;
    }
  }
}

/// Lies over the whole game while [busyProvider] has words. Nothing below can
/// be tapped meanwhile.
class BusyCover extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = ref.watch(busyProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (words != null) ...[
          const ModalBarrier(dismissible: false),
          // Something quick ends before this can be seen, so it doesn't flash.
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: const Interval(0.5, 1),
            builder: (context, shown, card) =>
                Opacity(opacity: shown, child: card),
            child: ColoredBox(
              color: Colors.black54,
              child: Center(child: _Card(words)),
            ),
          ),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const new(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Material(
      color: Palette.background,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Palette.metal, width: 3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 18,
          children: [
            const Spinner(size: 44),
            Semantics(
              liveRegion: true,
              child: Text(
                words,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A circle that turns while something is running. The words next to it say
/// what.
class Spinner extends StatelessWidget {
  const new({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        color: Palette.glow,
        strokeWidth: size / 9,
        strokeCap: StrokeCap.round,
      ),
    ),
  );
}
