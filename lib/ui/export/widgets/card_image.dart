import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:datebook/ui/core/themes/app_spacing.dart';
import 'package:datebook/ui/core/ui/card_view.dart';
import 'package:datebook/ui/core/ui/date_card.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Draws [card] as a PNG on the page colour, without its buttons (D124).
///
/// The card is built off screen in the app's overlay so it inherits the
/// theme, language and fonts, then removed.
Future<Uint8List> cardImage(BuildContext context, CardView card) async {
  if (card.photo case final path?) {
    await precacheImage(FileImage(File(path)), context);
  }
  if (!context.mounted) throw StateError('The screen closed.');
  final overlay = Overlay.of(context, rootOverlay: true);
  final key = GlobalKey();
  final media = MediaQuery.of(context)
      .copyWith(textScaler: TextScaler.noScaling);
  final entry = OverlayEntry(
    builder: (context) => Positioned(
      // Off the left edge, so it is painted but never seen.
      left: -2 * (AppSizes.shareCardWidth + 2 * AppSpacing.l),
      top: 0,
      child: MediaQuery(
        data: media,
        child: RepaintBoundary(
          key: key,
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: SizedBox(
                width: AppSizes.shareCardWidth,
                height: AppSizes.shareCardHeight,
                child: DateCard(card: card),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  try {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: AppSizes.sharePixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    entry
      ..remove()
      ..dispose();
  }
}

/// A file name from the card's names, without characters file systems
/// refuse.
String cardImageName(String names) {
  final safe = names.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '').trim();
  return '${safe.isEmpty ? 'Datebook' : safe}.png';
}
