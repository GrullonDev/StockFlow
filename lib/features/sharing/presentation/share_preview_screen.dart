import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';
import 'package:inventory_system/features/products/demo.dart';

import 'share_card.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../download_stub.dart'
    if (dart.library.js_interop) '../download_web.dart';

class SharePreviewScreen extends StatefulWidget {
  const SharePreviewScreen({super.key, required this.item});
  final Item item;
  @override
  State<SharePreviewScreen> createState() => _PreviewState();
}

class _PreviewState extends State<SharePreviewScreen> {
  final card = GlobalKey();
  late final caption = TextEditingController(text: widget.item.caption);
  bool ready = false, failed = false, busy = false;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    // Fixed configuration so the decoded image never depends on the window.
    final stream = widget.item.photo.image.resolve(
      const ImageConfiguration(devicePixelRatio: 1),
    );
    final listener = ImageStreamListener(
      (_, _) {
        if (_stream == null) {
          ready = true; // cached image delivered synchronously
        } else if (mounted) {
          setState(() => ready = true);
        }
      },
      onError: (e, s) {
        if (!mounted) return;
        setState(() => failed = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) message(AppLocalizations.of(context)!.retry);
        });
      },
    );
    _stream = stream;
    _listener = listener;
    stream.addListener(listener);
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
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
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final bytes = await renderCard(
        card.currentContext!.findRenderObject()! as RenderRepaintBoundary,
      );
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
                AspectRatio(
                  aspectRatio: shareCardWidth / shareCardHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Semantics(
                          container: true,
                          image: true,
                          label: shareCardLabel(p),
                          child: ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: RepaintBoundary(
                                key: card,
                                child: ShareCard(
                                  item: p,
                                  photoLoaded: ready,
                                  photoFailed: failed,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!ready && !failed)
                          Center(
                            // Static on purpose: no endless animation while loading.
                            child: Text(l.loading),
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
                  onPressed: busy || !ready || failed ? null : () => export(),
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
