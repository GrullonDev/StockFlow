import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inventory_system/app/theme.dart';
import 'package:inventory_system/features/products/demo.dart';

/// Logical (and exported) size of the social card in pixels.
const shareCardWidth = 1080.0;
const shareCardHeight = 1350.0;

/// Collapses runs of blank lines so many line breaks cannot eat the photo.
@visibleForTesting
String tidyDescription(String text) =>
    text.trim().replaceAll(RegExp(r'\n\s*\n(\s*\n)+'), '\n\n');

/// Spoken summary of the card; the card itself is excluded from semantics
/// because it is scaled for display.
String shareCardLabel(Item item) => [
  item.title,
  item.description,
  item.stock.category,
  item.brand,
].map((s) => s.trim()).where((s) => s.isNotEmpty).join('. ');

/// Fixed 1080x1350 template. It never reads ambient theme, text scale,
/// brightness or pixel ratio, so every width renders the same pixels.
/// Only title, description, category, brand and the photo are used: no stock.
class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.item,
    this.photoFailed = false,
    this.photoLoaded = true,
  });

  final Item item;
  final bool photoFailed, photoLoaded;

  static const _scheme = StockFlowColors.onSurface;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context) ?? const MediaQueryData();
    return MediaQuery(
      data: media.copyWith(
        size: const Size(shareCardWidth, shareCardHeight),
        devicePixelRatio: 1,
        textScaler: TextScaler.noScaling,
        platformBrightness: Brightness.light,
        boldText: false,
        disableAnimations: true,
      ),
      child: Theme(
        data: AppTheme.light,
        child: Builder(builder: _card),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final base = Theme.of(context).textTheme.bodyLarge!;
    TextStyle style(double size, FontWeight weight, Color color, double h) =>
        base.copyWith(
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: h,
          letterSpacing: 0,
        );
    final title = item.title.trim();
    final titleSize = title.length <= 30
        ? 76.0
        : title.length <= 55
        ? 64.0
        : 56.0;
    return SizedBox(
      width: shareCardWidth,
      height: shareCardHeight,
      child: ClipRect(
        child: ColoredBox(
          color: StockFlowColors.surface,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: DefaultTextStyle(
              style: style(42, FontWeight.w400, _scheme, 1.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: StockFlowColors.primary,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 56,
                        vertical: 28,
                      ),
                      child: Text(
                        item.brand.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: style(
                          44,
                          FontWeight.w700,
                          StockFlowColors.onPrimary,
                          1.2,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ColoredBox(
                      color: StockFlowColors.surfaceContainerLowest,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _photo(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(56, 32, 56, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.stock.category.trim().toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: style(
                            34,
                            FontWeight.w700,
                            StockFlowColors.primary,
                            1.25,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: style(
                            titleSize,
                            FontWeight.w700,
                            StockFlowColors.onSurface,
                            1.1,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          tidyDescription(item.description),
                          maxLines: 8,
                          overflow: TextOverflow.ellipsis,
                          style: style(
                            40,
                            FontWeight.w400,
                            StockFlowColors.onSurfaceVariant,
                            1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo() {
    if (photoFailed) {
      return const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 160,
          color: StockFlowColors.outline,
        ),
      );
    }
    if (!photoLoaded) return const SizedBox.expand();
    return Image(
      image: item.photo.image,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 160,
          color: StockFlowColors.outline,
        ),
      ),
    );
  }
}

/// Captures [boundary] as a PNG at exactly 1:1 logical pixels (1080x1350).
Future<Uint8List> renderCard(RenderRepaintBoundary boundary) async {
  // toImage asserts when a repaint is pending; let pending frames finish.
  for (var i = 0; i < 5 && boundary.debugNeedsPaint; i++) {
    await WidgetsBinding.instance.endOfFrame;
  }
  final image = await boundary.toImage(pixelRatio: 1);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('PNG encoding failed');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
