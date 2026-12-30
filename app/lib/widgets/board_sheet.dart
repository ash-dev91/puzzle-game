import 'package:brain_crown/theme.dart';
import 'package:brain_crown/widgets/school.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Brings a piece of the board up from the lower edge of the screen. The
/// [closing] says what a tap beside it does.
Future<T?> showBoardSheet<T>(
  BuildContext context, {
  required String closing,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: Palette.background,
  isScrollControlled: true,
  barrierLabel: closing,
  builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: barsOnBoard,
    child: builder(context),
  ),
);
