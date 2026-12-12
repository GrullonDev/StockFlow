import 'package:inventory_system/features/products/data/catalog_repository.dart';

import 'confirm.dart';
import 'stock_dialog.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key, required this.page, this.category});
  final String page;
  final String? category;
  @override
  ConsumerState<ProductsScreen> createState() => _ProductsState();
}

class _ProductsState extends ConsumerState<ProductsScreen> {
  String search = '';
  late String? category = widget.category;
  @override
  Widget build(BuildContext context) {
    final items = ref.watch(catalog).requireValue;
    final l = AppLocalizations.of(context)!;
    final groups = items.map((i) => i.stock.category).toSet();
    final list = items
        .where(
          (i) =>
              (category == null || category == i.stock.category) &&
              i.caption.toLowerCase().contains(search),
        )
        .toList();
    final theme = Theme.of(context);
    final products = widget.page == 'products';
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Chip(label: Text(l.demo), padding: EdgeInsets.zero),
          ),
        ],
      ),
      floatingActionButton: products
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/products/new'),
              icon: const Icon(Icons.add),
              label: Text(l.newProduct),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(switch (widget.page) {
              'settings' => l.settings,
              'categories' => l.categories,
              'dashboard' => l.dashboard,
              _ => l.products,
            }, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            if (products) ...[
              TextField(
                decoration: InputDecoration(
                  labelText: l.search,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (v) =>
                    setState(() => search = v.trim().toLowerCase()),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final group in [null, ...groups])
                    ChoiceChip(
                      label: Text(group ?? l.allGroups),
                      selected: category == group,
                      onSelected: (_) => setState(() => category = group),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (list.isEmpty) Text(l.noProducts),
              LayoutBuilder(
                builder: (context, c) {
                  final columns = (c.maxWidth / 300).floor().clamp(1, 3);
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final item in list)
                        SizedBox(
                          width: (c.maxWidth - 16 * (columns - 1)) / columns,
                          child: Card(
                            margin: EdgeInsets.zero,
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image(
                                  image: item.photo.image,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: c.maxWidth > 900 ? 258 : 198,
                                  semanticLabel: item.title,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.brand} · ${item.stock.category}',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                            ),
                                      ),
                                      Text(
                                        item.title,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      Text(
                                        '${l.quantity} · ${amountText(l, item.stock.count, item.stock.unit)}',
                                      ),
                                      const Divider(),
                                      Wrap(
                                        children: [
                                          TextButton.icon(
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                            ),
                                            onPressed: () => context.go(
                                              '/products/${item.id}/edit',
                                            ),
                                            label: Text(l.editItem),
                                          ),
                                          TextButton.icon(
                                            icon: const Icon(Icons.ios_share),
                                            onPressed: () => context.push(
                                              '/products/${item.id}/share',
                                            ),
                                            label: Text(l.share),
                                          ),
                                          TextButton.icon(
                                            onPressed: () =>
                                                openStock(context, item),
                                            icon: const Icon(Icons.swap_vert),
                                            label: Text(l.stockAction),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ] else if (widget.page == 'settings') ...[
              Text(l.session),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  if (!await confirm(context, l.resetQuestion, l.resetNow) ||
                      !context.mounted) {
                    return;
                  }
                  try {
                    await ref.read(catalog.notifier).reset();
                    if (context.mounted) {
                      feedbackMessage(context, l.resetDone);
                      context.go('/login');
                    }
                  } catch (e) {
                    if (context.mounted) {
                      feedbackMessage(context, saveError(l, e));
                    }
                  }
                },
                child: Text(l.resetDemo),
              ),
            ] else if (widget.page == 'categories') ...[
              for (final g in groups)
                ListTile(
                  title: Text(g),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(
                    Uri(
                      path: '/products',
                      queryParameters: {'category': g},
                    ).toString(),
                  ),
                ),
            ] else ...[
              Text(l.session),
              ListTile(
                title: Text('${l.products} · ${items.length}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/products'),
              ),
              ListTile(
                title: Text('${l.categories} · ${groups.length}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/categories'),
              ),
              LatestChanges(items),
            ],
          ],
        ),
      ),
    );
  }
}
