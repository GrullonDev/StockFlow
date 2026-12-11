import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductFormScreen extends ConsumerWidget {
  const ProductFormScreen({super.key, this.productId});
  final String? productId;

  bool get isEditing => productId != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: const Center(child: Text('Formulario de producto')),
    );
  }
}
