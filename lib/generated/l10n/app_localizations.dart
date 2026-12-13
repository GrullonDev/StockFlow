// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'StockFlow'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get login;

  /// No description provided for @register.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get register;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @dashboard.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get dashboard;

  /// No description provided for @products.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get products;

  /// No description provided for @categories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categories;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @newProduct.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get newProduct;

  /// No description provided for @editProduct.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get editProduct;

  /// No description provided for @productName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto'**
  String get productName;

  /// No description provided for @description.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get description;

  /// No description provided for @price.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get price;

  /// No description provided for @quantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get quantity;

  /// No description provided for @category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category;

  /// No description provided for @stockMovement.
  ///
  /// In es, this message translates to:
  /// **'Movimiento de stock'**
  String get stockMovement;

  /// No description provided for @movementHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial de movimientos'**
  String get movementHistory;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @archive.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get archive;

  /// No description provided for @search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @noProducts.
  ///
  /// In es, this message translates to:
  /// **'No hay productos'**
  String get noProducts;

  /// No description provided for @noCategories.
  ///
  /// In es, this message translates to:
  /// **'No hay categorías'**
  String get noCategories;

  /// No description provided for @lowStock.
  ///
  /// In es, this message translates to:
  /// **'Stock bajo'**
  String get lowStock;

  /// No description provided for @stockIn.
  ///
  /// In es, this message translates to:
  /// **'Entrada'**
  String get stockIn;

  /// No description provided for @stockOut.
  ///
  /// In es, this message translates to:
  /// **'Salida'**
  String get stockOut;

  /// No description provided for @adjustment.
  ///
  /// In es, this message translates to:
  /// **'Ajuste'**
  String get adjustment;

  /// No description provided for @enter.
  ///
  /// In es, this message translates to:
  /// **'Entrar a la demo'**
  String get enter;

  /// No description provided for @session.
  ///
  /// In es, this message translates to:
  /// **'Tus productos y fotos de ejemplo se guardan solo en este navegador o dispositivo.'**
  String get session;

  /// No description provided for @demo.
  ///
  /// In es, this message translates to:
  /// **'DEMO'**
  String get demo;

  /// No description provided for @allGroups.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get allGroups;

  /// No description provided for @piece.
  ///
  /// In es, this message translates to:
  /// **'pieza'**
  String get piece;

  /// No description provided for @box.
  ///
  /// In es, this message translates to:
  /// **'caja'**
  String get box;

  /// No description provided for @pack.
  ///
  /// In es, this message translates to:
  /// **'paquete'**
  String get pack;

  /// No description provided for @editItem.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get editItem;

  /// No description provided for @resetDemo.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar demo y borrar cambios'**
  String get resetDemo;

  /// No description provided for @pickFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la foto. Usa la galería o elige una imagen válida de hasta 10 MB.'**
  String get pickFailed;

  /// No description provided for @needPhoto.
  ///
  /// In es, this message translates to:
  /// **'Elige una foto para continuar.'**
  String get needPhoto;

  /// No description provided for @manual.
  ///
  /// In es, this message translates to:
  /// **'Solo hay sugerencias para las fotos de ejemplo. No analizamos esta imagen. Completa los datos manualmente.'**
  String get manual;

  /// No description provided for @samples.
  ///
  /// In es, this message translates to:
  /// **'Fotos de ejemplo'**
  String get samples;

  /// No description provided for @camera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get gallery;

  /// No description provided for @upload.
  ///
  /// In es, this message translates to:
  /// **'Subir imagen'**
  String get upload;

  /// No description provided for @suggest.
  ///
  /// In es, this message translates to:
  /// **'Sugerir desde una foto (demo)'**
  String get suggest;

  /// No description provided for @brand.
  ///
  /// In es, this message translates to:
  /// **'Marca del vendedor'**
  String get brand;

  /// No description provided for @requiredField.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get requiredField;

  /// No description provided for @integerHint.
  ///
  /// In es, this message translates to:
  /// **'Usa de 1 a 9 dígitos, sin decimales.'**
  String get integerHint;

  /// No description provided for @measure.
  ///
  /// In es, this message translates to:
  /// **'Unidad de medida'**
  String get measure;

  /// No description provided for @review.
  ///
  /// In es, this message translates to:
  /// **'Revisar sugerencia'**
  String get review;

  /// No description provided for @visibleOnly.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo fijo. Solo se cuentan unidades visibles, sin estimar el contenido de envases cerrados.'**
  String get visibleOnly;

  /// No description provided for @apply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar al formulario'**
  String get apply;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar. Intenta de nuevo.'**
  String get retry;

  /// No description provided for @copied.
  ///
  /// In es, this message translates to:
  /// **'Texto copiado'**
  String get copied;

  /// No description provided for @preview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get preview;

  /// No description provided for @caption.
  ///
  /// In es, this message translates to:
  /// **'Texto de la publicación'**
  String get caption;

  /// No description provided for @downloadImage.
  ///
  /// In es, this message translates to:
  /// **'Descargar imagen'**
  String get downloadImage;

  /// No description provided for @copyText.
  ///
  /// In es, this message translates to:
  /// **'Copiar texto'**
  String get copyText;

  /// No description provided for @pieces.
  ///
  /// In es, this message translates to:
  /// **'piezas'**
  String get pieces;

  /// No description provided for @boxes.
  ///
  /// In es, this message translates to:
  /// **'cajas'**
  String get boxes;

  /// No description provided for @packs.
  ///
  /// In es, this message translates to:
  /// **'paquetes'**
  String get packs;

  /// No description provided for @discardQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar los cambios sin guardar?'**
  String get discardQuestion;

  /// No description provided for @discard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @resetQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar los cambios y restaurar solo los ejemplos?'**
  String get resetQuestion;

  /// No description provided for @resetNow.
  ///
  /// In es, this message translates to:
  /// **'Restaurar ejemplos'**
  String get resetNow;

  /// No description provided for @resetDone.
  ///
  /// In es, this message translates to:
  /// **'Ejemplos restaurados'**
  String get resetDone;

  /// No description provided for @savedHere.
  ///
  /// In es, this message translates to:
  /// **'Producto guardado localmente'**
  String get savedHere;

  /// No description provided for @saveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar. Revisa el espacio disponible y vuelve a intentarlo.'**
  String get saveFailed;

  /// No description provided for @loadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el inventario local. Los datos no se han reemplazado.'**
  String get loadFailed;

  /// No description provided for @retryLoad.
  ///
  /// In es, this message translates to:
  /// **'Volver a intentar'**
  String get retryLoad;

  /// No description provided for @recount.
  ///
  /// In es, this message translates to:
  /// **'Recuento'**
  String get recount;

  /// No description provided for @latestChanges.
  ///
  /// In es, this message translates to:
  /// **'Últimos movimientos'**
  String get latestChanges;

  /// No description provided for @noChanges.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos'**
  String get noChanges;

  /// No description provided for @stockSaved.
  ///
  /// In es, this message translates to:
  /// **'Cambio guardado localmente'**
  String get stockSaved;

  /// No description provided for @insufficient.
  ///
  /// In es, this message translates to:
  /// **'Stock insuficiente'**
  String get insufficient;

  /// No description provided for @positiveAmount.
  ///
  /// In es, this message translates to:
  /// **'Usa una cantidad mayor que cero'**
  String get positiveAmount;

  /// No description provided for @currentStock.
  ///
  /// In es, this message translates to:
  /// **'Stock actual'**
  String get currentStock;

  /// No description provided for @newTotal.
  ///
  /// In es, this message translates to:
  /// **'Nuevo total'**
  String get newTotal;

  /// No description provided for @reason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get reason;

  /// No description provided for @confirmChange.
  ///
  /// In es, this message translates to:
  /// **'Confirmar cambio'**
  String get confirmChange;

  /// No description provided for @stockAction.
  ///
  /// In es, this message translates to:
  /// **'Stock'**
  String get stockAction;

  /// No description provided for @staleCatalog.
  ///
  /// In es, this message translates to:
  /// **'El inventario cambió en otra pestaña. Copia tus cambios y recarga antes de continuar.'**
  String get staleCatalog;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
