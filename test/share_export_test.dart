import 'dart:io';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_system/features/products/demo.dart';
import 'package:inventory_system/features/sharing/presentation/share_card.dart';
import 'package:inventory_system/features/sharing/presentation/share_preview_screen.dart';
import 'package:inventory_system/generated/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _stock = (count: 4321, category: 'Cocina', unit: Measure.box);

Item _item({
  String title = 'Tazas Terracota',
  String description = 'Cerámica esmaltada para tu café de la mañana.',
  String brand = 'Casa Nube',
  String category = 'Cocina',
  Photo photo = const Sample(0),
}) => Item(1, title, description, brand, photo, (
  count: 4321,
  category: category,
  unit: Measure.box,
));

// Realistic Spanish copy at the form limits (80 / 300 / 80 / 80).
final _long = _item(
  title: 'Juego de tazas artesanales de cerámica esmaltada para el café',
  description:
      'Cada pieza está torneada y pintada a mano en nuestro taller de '
      'Antigua. Resiste el lavavajillas y el microondas, conserva el calor '
      'del café y llega en una caja reciclada lista para regalar. Envíos '
      'a toda Guatemala y atención por WhatsApp todos los días.',
  brand: 'Cerámica y Cestería Artesanal de la Antigua Guatemala, S. A.',
  category: 'Cocina, mesa y utensilios de cerámica para el hogar y regalos',
);

String _to80(String s) =>
    '$s ñandú ñandú ñandú ñandú ñandú ñandú ñandú'.substring(0, 80);

String _spaces(int n) => List.filled(n, 'x').join();

Future<void> _loadFont() async {
  // flutter_test renders with Ahem (very wide boxes); use real Roboto from
  // the Flutter SDK cache under the theme's family name.
  final root = Platform.environment['FLUTTER_ROOT'];
  final loader = FontLoader('Instrument Sans');
  for (final f in ['Regular', 'Bold']) {
    final file = File('$root/bin/cache/artifacts/material_fonts/Roboto-$f.ttf');
    loader.addFont(
      Future.value(
        ByteData.sublistView(Uint8List.fromList(file.readAsBytesSync())),
      ),
    );
  }
  await loader.load();
}

class _Rig {
  _Rig(this.t);
  final WidgetTester t;
  final key = GlobalKey();

  Future<void> pump(
    Item item, {
    double width = 390,
    double dpr = 1,
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    t.view.devicePixelRatio = dpr;
    t.view.physicalSize = Size(width * dpr, 900 * dpr);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    t.platformDispatcher.platformBrightnessTestValue = brightness;
    await t.pumpWidget(
      MaterialApp(
        key: key,
        locale: const Locale('es'),
        theme: brightness == Brightness.dark ? ThemeData.dark() : null,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          GlobalCupertinoLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          ...AppLocalizations.localizationsDelegates,
        ],
        home: SharePreviewScreen(item: item),
      ),
    );
    await settle();
  }

  Future<void> settle() async {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
  }

  RenderRepaintBoundary get boundary => t.renderObject<RenderRepaintBoundary>(
    find
        .descendant(
          of: find.byType(FittedBox),
          matching: find.byType(RepaintBoundary),
        )
        .first,
  );

  Future<Uint8List> png() async =>
      (await t.runAsync(() => renderCard(boundary)))!;

  Future<({int w, int h, Uint8List rgba})> decode() async {
    final bytes = await png();
    return (await t.runAsync(() async {
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      final data = await image.toByteData();
      final r = (
        w: image.width,
        h: image.height,
        rgba: data!.buffer.asUint8List(),
      );
      image.dispose();
      return r;
    }))!;
  }
}

void main() {
  setUpAll(_loadFont);
  tearDown(() {});

  Future<void> reset(WidgetTester t) async {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    t.platformDispatcher.clearAllTestValues();
  }

  testWidgets('PNG is 1080x1350 at every width and pixel ratio', (t) async {
    addTearDown(() => reset(t));
    final rig = _Rig(t);
    for (final dpr in [1.0, 2.0]) {
      for (final w in [320.0, 390.0, 768.0, 1440.0]) {
        await rig.pump(_item(), width: w, dpr: dpr);
        final d = await rig.decode();
        expect((d.w, d.h), (1080, 1350), reason: 'width $w dpr $dpr');
      }
    }
  });

  testWidgets('pixels are identical across widths, dpr, text scale, theme', (
    t,
  ) async {
    addTearDown(() => reset(t));
    final rig = _Rig(t);
    for (final item in [_item(), _long]) {
      await rig.pump(item, width: 320);
      final base = await rig.decode();
      for (final v in <(double, double, double, Brightness)>[
        (1440, 1, 1, Brightness.light),
        (768, 2, 1, Brightness.light),
        (320, 2, 1, Brightness.light),
        (390, 1, 2.0, Brightness.dark),
        (1440, 2, 1.5, Brightness.dark),
      ]) {
        await rig.pump(
          item,
          width: v.$1,
          dpr: v.$2,
          textScale: v.$3,
          brightness: v.$4,
        );
        final d = await rig.decode();
        expect(d.rgba, base.rgba, reason: '$v differs from 320@1x');
      }
    }
  });

  testWidgets('optionally dumps sample PNGs for visual review', (t) async {
    final out = Platform.environment['SHARE_EXPORT_OUT'];
    if (out == null) return;
    addTearDown(() => reset(t));
    final rig = _Rig(t);
    final extreme = _item(
      title: _spaces(80),
      brand: _spaces(80),
      category: _spaces(80),
      description: List.filled(150, 'a').join('\n'),
    );
    for (final e in {
      'fixture': _item(),
      'long': _long,
      'extreme': extreme,
    }.entries) {
      await rig.pump(e.value, width: 1440);
      File('$out/vm-${e.key}.png').writeAsBytesSync(await rig.png());
    }
  });

  testWidgets('preview scales the card with no horizontal overflow at 320', (
    t,
  ) async {
    addTearDown(() => reset(t));
    final rig = _Rig(t);
    await rig.pump(_long, width: 320);
    expect(t.takeException(), isNull);
    final size = t.getSize(find.byType(FittedBox).first);
    expect(size.width, lessThanOrEqualTo(320));
    expect(size.height / size.width, closeTo(1350 / 1080, 0.01));
    // Screen readers still get the product information.
    final label = shareCardLabel(_long);
    expect(find.bySemanticsLabel(label), findsOneWidget);
  });

  group('long copy at the form limits', () {
    void checkFits(WidgetTester t, {double minPhoto = 280}) {
      final paragraphs = t
          .renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(ShareCard),
              matching: find.byType(RichText),
            ),
          )
          .toList();
      expect(paragraphs, hasLength(4));
      for (final p in paragraphs) {
        expect(p.didExceedMaxLines, isFalse, reason: p.text.toPlainText());
      }
      final desc = paragraphs.last;
      expect(desc.text.style!.fontSize, greaterThanOrEqualTo(40));
      final photo = t.getSize(
        find.descendant(
          of: find.byType(ShareCard),
          matching: find.byType(Image),
        ),
      );
      expect(photo.height, greaterThanOrEqualTo(minPhoto));
      expect(t.takeException(), isNull);
    }

    testWidgets('realistic Spanish copy is complete and photo stays', (
      t,
    ) async {
      addTearDown(() => reset(t));
      expect(_long.title.length, lessThanOrEqualTo(80));
      expect(_long.description.length, lessThanOrEqualTo(300));
      expect(_long.brand.length, lessThanOrEqualTo(80));
      expect(_long.stock.category.length, lessThanOrEqualTo(80));
      final rig = _Rig(t);
      await rig.pump(_long, width: 1440);
      checkFits(t);
    });

    testWidgets('limit-length copy, 80-char title/brand/category', (t) async {
      addTearDown(() => reset(t));
      final rig = _Rig(t);
      final item = _item(
        title: _to80(
          'Ñandú de cerámica pintada a mano con acabado satinado y base de madera',
        ),
        brand: _to80(
          'Taller Ángeles y Compañía de Artesanías Tradicionales Guatemaltecas',
        ),
        category: _to80(
          'Decoración, ceremonias y aniversarios para el hogar de la familia',
        ),
        description:
            ('Qué belleza más útil, además es económica y está bien hecha. ' *
                    6)
                .substring(0, 300),
      );
      expect(item.title.length, 80);
      await rig.pump(item, width: 390);
      checkFits(t);
    });

    testWidgets('many line breaks and an unbroken word degrade cleanly', (
      t,
    ) async {
      addTearDown(() => reset(t));
      final rig = _Rig(t);
      final item = _item(
        title: _spaces(80),
        brand: _spaces(80),
        category: _spaces(80),
        description: List.filled(150, 'a').join('\n'),
      );
      await rig.pump(item, width: 390);
      final paragraphs = t.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(ShareCard),
          matching: find.byType(RichText),
        ),
      );
      // Title (unbroken 80 chars) must still fit entirely.
      final title = paragraphs.elementAt(2);
      expect(title.didExceedMaxLines, isFalse);
      final photo = t.getSize(
        find.descendant(
          of: find.byType(ShareCard),
          matching: find.byType(Image),
        ),
      );
      expect(photo.height, greaterThanOrEqualTo(280));
      expect(t.takeException(), isNull);
      final d = await rig.decode();
      expect((d.w, d.h), (1080, 1350));
    });
  });

  testWidgets('caption is separate: editing keeps PNG, copy uses edited text', (
    t,
  ) async {
    addTearDown(() => reset(t));
    String? clip;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clip = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final rig = _Rig(t);
    await rig.pump(_item(), width: 390);
    final before = await rig.decode();
    await t.enterText(find.byType(TextField), 'Oferta de hoy: ¡Tazas únicas!');
    await t.pump();
    final after = await rig.decode();
    expect(after.rgba, before.rgba);
    await t.tap(find.text('Copiar texto'));
    await t.pump();
    expect(clip, 'Oferta de hoy: ¡Tazas únicas!');
  });

  testWidgets('no quantity or unit in the card or default caption', (t) async {
    addTearDown(() => reset(t));
    final rig = _Rig(t);
    final item = _item();
    await rig.pump(item);
    final cardTexts = t
        .widgetList<RichText>(
          find.descendant(
            of: find.byType(ShareCard),
            matching: find.byType(RichText),
          ),
        )
        .map((w) => w.text.toPlainText())
        .join('|');
    expect(cardTexts, isNot(contains('4321')));
    expect(cardTexts.toLowerCase(), isNot(contains('caja')));
    expect(cardTexts, isNot(contains('Cantidad')));
    expect(item.caption, isNot(contains('4321')));
    expect(shareCardLabel(item), isNot(contains('4321')));
    expect(_stock.count, 4321); // fixture sanity
  });

  testWidgets('export disabled while the photo decodes, enabled after', (
    t,
  ) async {
    PaintingBinding.instance.imageCache.clear();
    addTearDown(() => reset(t));
    t.view.physicalSize = const Size(390, 900);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          GlobalCupertinoLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          ...AppLocalizations.localizationsDelegates,
        ],
        home: SharePreviewScreen(item: _item()),
      ),
    );
    FilledButton button() => t.widget(find.byType(FilledButton));
    expect(button().onPressed, isNull);
    expect(find.text('Cargando...'), findsOneWidget);
    await _Rig(t).settle();
    expect(button().onPressed, isNotNull);
    expect(find.text('Cargando...'), findsNothing);
  });

  testWidgets('photo error keeps export disabled and shows retry message', (
    t,
  ) async {
    addTearDown(() => reset(t));
    final rig = _Rig(t);
    await rig.pump(_item(photo: Upload(Uint8List.fromList([1, 2, 3]))));
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(
      find.text('No se pudo completar. Intenta de nuevo.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
  });
}
