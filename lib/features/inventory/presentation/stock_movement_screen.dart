import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StockMovementScreen extends ConsumerWidget {
  const StockMovementScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movimiento de stock')),
      body: Center(child: Text('Registrar movimiento para: $productId')),
    );
  }
}
