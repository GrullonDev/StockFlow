// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'StockFlow';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get dashboard => 'Inicio';

  @override
  String get products => 'Productos';

  @override
  String get categories => 'Categorías';

  @override
  String get settings => 'Ajustes';

  @override
  String get newProduct => 'Nuevo producto';

  @override
  String get editProduct => 'Editar producto';

  @override
  String get productName => 'Nombre del producto';

  @override
  String get description => 'Descripción';

  @override
  String get price => 'Precio';

  @override
  String get quantity => 'Cantidad';

  @override
  String get category => 'Categoría';

  @override
  String get stockMovement => 'Movimiento de stock';

  @override
  String get movementHistory => 'Historial de movimientos';

  @override
  String get share => 'Compartir';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get archive => 'Archivar';

  @override
  String get search => 'Buscar';

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String get noProducts => 'No hay productos';

  @override
  String get noCategories => 'No hay categorías';

  @override
  String get lowStock => 'Stock bajo';

  @override
  String get stockIn => 'Entrada';

  @override
  String get stockOut => 'Salida';

  @override
  String get adjustment => 'Ajuste';

  @override
  String get enter => 'Entrar a la demo';

  @override
  String get session =>
      'Tus productos y fotos de ejemplo se guardan solo en este navegador o dispositivo.';

  @override
  String get demo => 'DEMO';

  @override
  String get allGroups => 'Todas';

  @override
  String get piece => 'pieza';

  @override
  String get box => 'caja';

  @override
  String get pack => 'paquete';

  @override
  String get editItem => 'Editar';

  @override
  String get resetDemo => 'Reiniciar demo y borrar cambios';

  @override
  String get pickFailed =>
      'No se pudo abrir la foto. Usa la galería o elige una imagen válida de hasta 10 MB.';

  @override
  String get needPhoto => 'Elige una foto para continuar.';

  @override
  String get manual =>
      'Solo hay sugerencias para las fotos de ejemplo. No analizamos esta imagen. Completa los datos manualmente.';

  @override
  String get samples => 'Fotos de ejemplo';

  @override
  String get camera => 'Cámara';

  @override
  String get gallery => 'Galería';

  @override
  String get upload => 'Subir imagen';

  @override
  String get suggest => 'Sugerir desde una foto (demo)';

  @override
  String get brand => 'Marca del vendedor';

  @override
  String get requiredField => 'Campo obligatorio';

  @override
  String get integerHint => 'Usa de 1 a 9 dígitos, sin decimales.';

  @override
  String get measure => 'Unidad de medida';

  @override
  String get review => 'Revisar sugerencia';

  @override
  String get visibleOnly =>
      'Ejemplo fijo. Solo se cuentan unidades visibles, sin estimar el contenido de envases cerrados.';

  @override
  String get apply => 'Aplicar al formulario';

  @override
  String get retry => 'No se pudo completar. Intenta de nuevo.';

  @override
  String get copied => 'Texto copiado';

  @override
  String get preview => 'Vista previa';

  @override
  String get caption => 'Texto de la publicación';

  @override
  String get downloadImage => 'Descargar imagen';

  @override
  String get copyText => 'Copiar texto';

  @override
  String get pieces => 'piezas';

  @override
  String get boxes => 'cajas';

  @override
  String get packs => 'paquetes';

  @override
  String get discardQuestion => '¿Descartar los cambios sin guardar?';

  @override
  String get discard => 'Descartar';

  @override
  String get resetQuestion =>
      '¿Borrar los cambios y restaurar solo los ejemplos?';

  @override
  String get resetNow => 'Restaurar ejemplos';

  @override
  String get resetDone => 'Ejemplos restaurados';

  @override
  String get savedHere => 'Producto guardado localmente';

  @override
  String get saveFailed =>
      'No se pudo guardar. Revisa el espacio disponible y vuelve a intentarlo.';

  @override
  String get loadFailed =>
      'No se pudo cargar el inventario local. Los datos no se han reemplazado.';

  @override
  String get retryLoad => 'Volver a intentar';

  @override
  String get recount => 'Recuento';

  @override
  String get latestChanges => 'Últimos movimientos';

  @override
  String get noChanges => 'Todavía no hay movimientos';

  @override
  String get stockSaved => 'Cambio guardado localmente';

  @override
  String get insufficient => 'Stock insuficiente';

  @override
  String get positiveAmount => 'Usa una cantidad mayor que cero';

  @override
  String get currentStock => 'Stock actual';

  @override
  String get newTotal => 'Nuevo total';

  @override
  String get reason => 'Motivo';

  @override
  String get confirmChange => 'Confirmar cambio';

  @override
  String get stockAction => 'Stock';

  @override
  String get staleCatalog =>
      'El inventario cambió en otra pestaña. Copia tus cambios y recarga antes de continuar.';
}
