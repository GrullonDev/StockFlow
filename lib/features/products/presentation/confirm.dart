import '../data/store.dart';

import 'package:material_ui/material_ui.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';

Future<bool> confirm(
  BuildContext context,
  String question,
  String action,
) async {
  final l = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(question),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

String saveError(AppLocalizations l, Object e) =>
    e is StaleCatalog ? l.staleCatalog : l.saveFailed;
void feedbackMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
