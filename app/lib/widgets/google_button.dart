import 'package:brain_crown/drawing/outline.dart';
import 'package:material_ui/material_ui.dart';

/// The button to sign in with Google. Its colours, sizes and words follow
/// Google's rules, so it doesn't look like the other buttons.
class GoogleButton extends StatelessWidget {
  const new({required this.onPressed, super.key});

  /// Null while it does nothing.
  final VoidCallback? onPressed;

  static const _ink = Color(0xFF1F1F1F);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    child: Opacity(
      opacity: onPressed == null ? 0.6 : 1,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFF747775)),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 12,
                children: [
                  CustomPaint(size: Size.square(24), painter: _GoogleLogo()),
                  Flexible(
                    child: Text(
                      'Continue with Google',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontFamilyFallback: ['Lexend'],
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The G in its four colours. It must not be changed.
class _GoogleLogo extends CustomPainter {
  const new();

  static const double _size = 48;

  static final List<(Color, Path)> _parts = [
    for (final (colour, shape) in const [
      (
        Color(0xFFEA4335),
        'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 '
            '14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 '
            '9.5z',
      ),
      (
        Color(0xFF4285F4),
        'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 '
            '5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
      ),
      (
        Color(0xFFFBBC05),
        'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98 '
            '-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97 '
            '-6.19z',
      ),
      (
        Color(0xFF34A853),
        'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 '
            '2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 '
            '24 48z',
      ),
    ])
      (colour, outline(shape)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _size);
    for (final (colour, path) in _parts) {
      canvas.drawPath(path, Paint()..color = colour);
    }
  }

  @override
  bool shouldRepaint(_GoogleLogo old) => false;
}
