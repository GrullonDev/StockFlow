import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';

import '../data/catalog_repository.dart';
import '../demo.dart';
import 'confirm.dart';

String operationName(AppLocalizations l, ActionType type) => switch (type) {
  ActionType.incoming => l.stockIn,
  ActionType.outgoing => l.stockOut,
  ActionType.recount => l.recount,
};
String amountText(AppLocalizations l, int amount, Measure unit) {
  final labels = amount == 1
      ? [l.piece, l.box, l.pack]
      : [l.pieces, l.boxes, l.packs];
  return '$amount ${labels[unit.index]}';
}

class HistoryEntry extends StatelessWidget {
  const HistoryEntry(this.change, {super.key, this.product});
  final Movement change;
  final String? product;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final when = DateFormat('dd/MM/yyyy HH:mm:ss')
        .format(change.timestamp.toLocal());
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text([?product, operationName(l, change.type)].join(' · ')),
      subtitle: Text(
        '${amountText(l, change.before, change.previousUnit)} → ${amountText(l, change.after, change.unit)}\n${change.reason} · $when',
      ),
    );
  }
}

class LatestChanges extends StatelessWidget {
  const LatestChanges(this.items, {super.key});
  final List<Item> items;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final latest = [
      for (final item in items)
        for (final m in item.history.take(5)) (item.title, m),
    ]..sort((a, b) => b.$2.timestamp.compareTo(a.$2.timestamp));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(l.latestChanges, style: Theme.of(context).textTheme.titleLarge),
        if (latest.isEmpty) Text(l.noChanges),
        for (final entry in latest.take(5))
          HistoryEntry(entry.$2, product: entry.$1),
      ],
    );
  }
}

Future<void> openStock(BuildContext context, Item item) async {
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => StockDialog(item),
  );
  if (saved == true && context.mounted) {
    feedbackMessage(context, AppLocalizations.of(context)!.stockSaved);
  }
}

class StockDialog extends ConsumerStatefulWidget {
  const StockDialog(this.item, {super.key});
  final Item item;
  @override
  ConsumerState<StockDialog> createState() => _DialogState();
}

class _DialogState extends ConsumerState<StockDialog> {
  final quantity = TextEditingController();
  final reason = TextEditingController();
  final form = GlobalKey<FormState>();
  ActionType type = ActionType.incoming;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    quantity.dispose();
    reason.dispose();
    super.dispose();
  }

  String? validate(String? raw) {
    final l = AppLocalizations.of(context)!;
    if (!RegExp(r'^[0-9]{1,9}$').hasMatch(raw!.trim())) return l.integerHint;
    try {
      Movement.result(type, widget.item.stock.count, int.parse(raw.trim()));
    } on InvalidMovement catch (e) {
      return switch (e.error) {
        StockError.negative => l.insufficient,
        StockError.amount => l.positiveAmount,
        _ => l.integerHint,
      };
    }
    return null;
  }

  Future<void> apply() async {
    if (!form.currentState!.validate()) return;
    final l = AppLocalizations.of(context)!;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref
          .read(catalog.notifier)
          .adjust(
            widget.item.id,
            type,
            int.parse(quantity.text.trim()),
            reason.text,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = saveError(l, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final item = widget.item;
    final unit = item.stock.unit;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.all(12),
        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        content: SizedBox(
          width: 440,
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${l.currentStock} · ${amountText(l, item.stock.count, unit)}',
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final t in ActionType.values)
                      ChoiceChip(
                        label: Text(operationName(l, t)),
                        selected: type == t,
                        onSelected: busy
                            ? null
                            : (_) => setState(() {
                                type = t;

                                quantity.clear();
                                error = null;
                              }),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: quantity,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: type == ActionType.recount
                        ? l.newTotal
                        : l.quantity,
                    suffixText: [l.piece, l.box, l.pack][unit.index],
                    errorMaxLines: 3,
                  ),
                  validator: validate,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: reason,
                  enabled: !busy,
                  maxLength: 120,
                  decoration: InputDecoration(labelText: l.reason),
                  validator: (v) => v!.trim().isEmpty ? l.requiredField : null,
                ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const Divider(),
                Text(
                  l.movementHistory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (item.history.isEmpty) Text(l.noChanges),
                for (final movement in item.history) HistoryEntry(movement),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: busy ? null : apply,
            child: Text(l.confirmChange),
          ),
        ],
      ),
    );
  }
}
