import 'package:brain_crown/data/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether to show still pictures, because the player or the phone asks for
/// it.
bool lessMotionOf(BuildContext context, WidgetRef ref) =>
    MediaQuery.disableAnimationsOf(context) ||
    ref.watch(settingsProvider.select((settings) => settings.lessMotion));
