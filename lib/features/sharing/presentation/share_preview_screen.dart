import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';
import 'package:inventory_system/features/products/demo.dart';

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../download_stub.dart'
    if (dart.library.js_interop) '../download_web.dart';

Future<Uint8List> renderCard(GlobalKey key) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
  try {
    return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
        .asUint8List();
  } finally {
    image.dispose();
  }
}

class SharePreviewScreen extends StatefulWidget {
  const SharePreviewScreen({super.key, required this.item});
  final Item item;
  @override
  State<SharePreviewScreen> createState() => _PreviewState();
}

class _PreviewState extends State<SharePreviewScreen> {
  final card = GlobalKey();
  late final caption = TextEditingController(text: widget.item.caption);
  bool ready = false, busy = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    var failed = false;
    precacheImage(
      widget.item.photo.image,
      context,
      onError: (e, s) {
        failed = true;
        if (mounted) message(AppLocalizations.of(context)!.retry);
      },
    ).then((_) {
      if (mounted && !failed) setState(() => ready = true);
    });
  }

  @override
  void dispose() {
    caption.dispose();
    super.dispose();
  }

  void message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> export({bool copy = false}) async {
    final l = AppLocalizations.of(context)!;
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    setState(() => busy = true);
    try {
      if (copy) {
        await Clipboard.setData(ClipboardData(text: caption.text));
        if (mounted) message(l.copied);
        return;
      }
      final bytes = await renderCard(card);
      if (!mounted) return;
      if (kIsWeb) {
        download(bytes);
      } else {
        final result = await Share.shareXFiles(
          [XFile.fromData(bytes, mimeType: 'image/png', name: 'stockflow.png')],
          fileNameOverrides: ['stockflow.png'],
          text: caption.text,
          sharePositionOrigin: origin,
        );
        if (mounted && result.status == ShareResultStatus.unavailable) {
          message(l.retry);
        }
      }
    } catch (_) {
      if (mounted) message(l.retry);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.item;
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/products'),
        ),
        title: Text(l.preview),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                RepaintBoundary(
                  key: card,
                  child: ColoredBox(
                    color: theme.colorScheme.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ColoredBox(
                          color: theme.colorScheme.primary,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              p.brand,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                        Image(
                          image: p.photo.image,
                          height: 280,
                          fit: BoxFit.contain,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.stock.category),
                              Text(
                                p.title,
                                style: theme.textTheme.headlineSmall,
                              ),
                              Text(p.description),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: caption,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: l.caption),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: busy || !ready ? null : () => export(),
                  icon: Icon(kIsWeb ? Icons.download : Icons.ios_share),
                  label: Text(kIsWeb ? l.downloadImage : l.share),
                ),
                TextButton(
                  onPressed: busy ? null : () => export(copy: true),
                  child: Text(l.copyText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
