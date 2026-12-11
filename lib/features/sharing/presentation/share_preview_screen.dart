import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SharePreviewScreen extends ConsumerWidget {
  const SharePreviewScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compartir producto')),
      body: Center(child: Text('Vista previa para compartir: $productId')),
    );
  }
}
