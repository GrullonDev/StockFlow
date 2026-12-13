import 'package:inventory_system/features/products/data/catalog_repository.dart';

import 'confirm.dart';
import 'unload_stub.dart' if (dart.library.js_interop) 'unload_web.dart';

import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';
import 'package:inventory_system/features/products/demo.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

final picker = Provider((_) => ImagePicker());

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.item});
  final Item? item;
  @override
  ConsumerState<ProductFormScreen> createState() => ProductFormState();
}

class ProductFormState extends ConsumerState<ProductFormScreen> {
  final key = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.item?.title);
  late final description = TextEditingController(
    text: widget.item?.description,
  );
  late final brand = TextEditingController(text: widget.item?.brand);
  late final stock = Draft(widget.item?.stock);
  late Photo? photo = widget.item?.photo;
  bool busy = false;
  String? error;
  late final VoidCallback stopGuard;
  @override
  void initState() {
    super.initState();
    stopGuard = guardUnload(() => !saved && dirty);
  }

  @override
  void dispose() {
    stopGuard();
    title.dispose();
    description.dispose();
    brand.dispose();
    stock.dispose();
    super.dispose();
  }

  Future<void> pick(ImageSource source) async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final file = await ref
          .read(picker)
          .pickImage(
            source: source,
            maxWidth: 1600,
            maxHeight: 1600,
            requestFullMetadata: false,
          );
      if (file == null) return;
      if (await file.length() > 10000000) throw const FormatException();
      final data = await file.readAsBytes();
      final decoded = await decodeImageFromList(data);
      decoded.dispose();
      if (mounted) photo = Upload(data);
    } catch (_) {
      if (mounted) error = l.pickFailed;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> suggest() async {
    final l = AppLocalizations.of(context)!;
    final result = photo == null ? null : ref.read(suggestions).lookup(photo!);
    if (result == null) {
      setState(() => error = photo == null ? l.needPhoto : l.manual);
      return;
    }
    final confirmed = await showDialog<Suggestion>(
      context: context,
      builder: (_) => Review(result),
    );
    if (confirmed != null && mounted) {
      setState(() {
        stock.category.text = confirmed.category;
        stock.quantity.text = confirmed.count.toString();
        stock.unit = confirmed.unit;
        error = null;
      });
    }
  }

  bool saved = false;
  Future<bool>? pendingExit;
  bool get dirty {
    final old = widget.item;
    final unchanged =
        title.text == (old?.title ?? '') &&
        description.text == (old?.description ?? '') &&
        brand.text == (old?.brand ?? '') &&
        stock.category.text == (old?.stock.category ?? '') &&
        stock.quantity.text == (old?.stock.count.toString() ?? '') &&
        stock.unit == (old?.stock.unit ?? Measure.piece) &&
        photo == old?.photo;
    return !unchanged;
  }

  Future<bool> allowExit() {
    if (busy) return Future.value(false);
    if (saved || !dirty) return Future.value(true);
    final l = AppLocalizations.of(context)!;
    return pendingExit ??= confirm(
      context,
      l.discardQuestion,
      l.discard,
    ).whenComplete(() => pendingExit = null);
  }

  void back() => context.go('/products');
  Future<void> save() async {
    final l = AppLocalizations.of(context)!;
    final valid = key.currentState!.validate();
    if (photo == null) {
      setState(() => error = AppLocalizations.of(context)!.needPhoto);
    }
    if (!valid || photo == null) return;
    setState(() => busy = true);
    try {
      await ref
          .read(catalog.notifier)
          .save(
            Item(
              widget.item?.id ??
                  ref
                      .read(catalog)
                      .requireValue
                      .fold<int>(0, (id, p) => p.id >= id ? p.id + 1 : id),
              title.text.trim(),
              description.text.trim(),
              brand.text.trim(),
              photo!,
              stock.value,
            ),
            editReason: l.editProduct,
          );
      if (!mounted) return;
      saved = true;
      feedbackMessage(context, l.savedHere);
    } catch (e) {
      if (mounted) feedbackMessage(context, saveError(l, e));
      return;
    } finally {
      if (mounted) setState(() => busy = false);
    }
    if (mounted) back();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: back),
        title: Text(widget.item == null ? l.newProduct : l.editProduct),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (photo != null) Image(image: photo!.image, height: 160),
                  Text(l.samples),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final i in seeds)
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(4),
                          ),
                          onPressed: busy
                              ? null
                              : () => setState(() {
                                  photo = i.photo;
                                  error = null;
                                }),
                          child: Image(
                            image: i.photo.image,
                            height: 54,
                            semanticLabel: i.title,
                          ),
                        ),
                    ],
                  ),
                  Wrap(
                    children: [
                      if (!kIsWeb)
                        TextButton.icon(
                          onPressed: busy
                              ? null
                              : () => pick(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera),
                          label: Text(l.camera),
                        ),
                      TextButton.icon(
                        onPressed: busy
                            ? null
                            : () => pick(ImageSource.gallery),
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(kIsWeb ? l.upload : l.gallery),
                      ),
                    ],
                  ),
                  if (busy) const LinearProgressIndicator(),
                  OutlinedButton(
                    onPressed: busy ? null : suggest,
                    child: Text(l.suggest),
                  ),
                  if (error != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  field(title, l.productName, l),
                  field(description, l.description, l, lines: 3),
                  field(brand, l.brand, l),
                  ...stock.fields(l, () => setState(() {})),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: busy ? null : save,
                    child: Text(l.save),
                  ),
                  TextButton(
                    onPressed: busy ? null : back,
                    child: Text(l.cancel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget field(
  TextEditingController c,
  String label,
  AppLocalizations l, {
  int lines = 1,
  bool number = false,
}) => Padding(
  padding: const EdgeInsets.only(top: 14),
  child: TextFormField(
    controller: c,
    maxLines: lines,
    inputFormatters: [LengthLimitingTextInputFormatter(lines > 1 ? 300 : 80)],
    keyboardType: number ? TextInputType.number : null,
    decoration: InputDecoration(labelText: label),
    validator: (v) {
      final text = v!.trim();
      if (text.isEmpty) return l.requiredField;
      if (number && !RegExp(r'^[0-9]{1,9}$').hasMatch(text)) {
        return l.integerHint;
      }
      return null;
    },
  ),
);

class Draft {
  Draft(Suggestion? s)
    : category = TextEditingController(text: s?.category),
      quantity = TextEditingController(text: s?.count.toString()),
      unit = s?.unit ?? Measure.piece;
  final TextEditingController category, quantity;
  Measure unit;
  Suggestion get value => (
    category: category.text.trim(),
    count: int.parse(quantity.text.trim()),
    unit: unit,
  );
  void dispose() {
    category.dispose();
    quantity.dispose();
  }

  List<Widget> fields(AppLocalizations l, VoidCallback refresh) => [
    field(category, l.category, l),
    field(quantity, l.quantity, l, number: true),
    const SizedBox(height: 14),
    DropdownButtonFormField<Measure>(
      key: ValueKey(unit),
      initialValue: unit,
      decoration: InputDecoration(labelText: l.measure),
      items: [
        for (final u in Measure.values)
          DropdownMenuItem(
            value: u,
            child: Text([l.piece, l.box, l.pack][u.index]),
          ),
      ],
      onChanged: (v) {
        unit = v!;
        refresh();
      },
    ),
  ];
}

class Review extends StatefulWidget {
  const Review(this.result, {super.key});
  final Suggestion result;
  @override
  State<Review> createState() => _ReviewState();
}

class _ReviewState extends State<Review> {
  final key = GlobalKey<FormState>();
  late final draft = Draft(widget.result);
  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(12),
      title: Text(l.review),
      content: Form(
        key: key,
        child: SizedBox(
          width: 360,
          child: Column(
            children: [
              Text(l.visibleOnly),
              ...draft.fields(l, () => setState(() {})),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => context.pop(), child: Text(l.cancel)),
        TextButton(
          onPressed: () {
            if (key.currentState!.validate()) context.pop(draft.value);
          },
          child: Text(l.apply),
        ),
      ],
    );
  }
}
