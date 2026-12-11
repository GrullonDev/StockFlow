import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MovementHistoryScreen extends ConsumerWidget {
  const MovementHistoryScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de movimientos')),
      body: Center(child: Text('Historial para: $productId')),
    );
  }
}
