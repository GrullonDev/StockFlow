# StockFlow · demo local

Usa Flutter 3.50.0 y Dart 3.14.0 con FVM. Desde una copia limpia con el SDK instalado, ejecuta

```sh
fvm flutter pub get
fvm flutter run -d chrome
```

Para Android o iOS ejecuta `fvm flutter devices` y luego `fvm flutter run -d <id>` con el dispositivo desbloqueado y el entorno nativo preparado. iOS requiere firma para instalar en equipo físico. No hacen falta credenciales, archivos de Firebase ni claves de API para el flujo demo.

## Recorrido

1. Pulsa **Entrar a la demo**. Busca “Salvia” o filtra por categoría. Las tres fotos sintéticas originales están en assets/images.
2. Crea un producto y elige una foto de ejemplo. En **Sugerir desde una foto (demo)** revisa la categoría, cantidad y unidad. La sugerencia es fija según la foto seleccionada. Solo cuenta piezas visibles o una caja cerrada. Aplicar modifica el borrador. Guardar modifica el catálogo.
3. Edita un producto. Usa una imagen propia desde el navegador o la galería si se rechaza la cámara. Las fotos externas, incluso copias de los ejemplos, requieren entrada manual.
4. En **Stock**, elige **Entrada** o **Salida** para sumar o restar una cantidad positiva, o **Recuento** para indicar el total (incluido cero). Escribe el motivo y confirma. El historial muestra las cantidades anterior y nueva, las unidades y la hora local. Cambiar la cantidad o unidad en Editar genera un recuento. Inicio muestra los cinco movimientos más recientes.
5. Pulsa **Compartir**. La imagen mide 1080 × 1350 píxeles en cualquier pantalla. Revisa la imagen con marca y edita el texto por separado. En web descarga el PNG y copia el texto. En móvil elige un destino en el menú del sistema o cancela. Cada aplicación decide si acepta imagen y texto. No se publica automáticamente.
6. **Ajustes → Reiniciar demo y borrar cambios** pide confirmación antes de restaurar solo los ejemplos y eliminar el historial. El catálogo y las fotos sobreviven al reinicio en el almacenamiento privado de la app o en IndexedDB del mismo perfil y origen web (incluido el puerto). Usa una sola pestaña. Borrar los datos del sitio, usar una ventana privada o desinstalar la app puede eliminar el inventario. Los archivos descargados y el portapapeles quedan fuera del reinicio.

La cantidad es un dato editable de demostración. No hay identificación de usuarios, sincronización, movimientos reales ni análisis de imágenes. Las clases Firebase heredadas quedan fuera del flujo. El proveedor suggestions se puede sustituir en Riverpod. La dependencia directa web (Dart, BSD, ya transitiva) permite descargar el PNG mediante Blob sin subir archivos.

## Verificación

```sh
fvm flutter analyze
fvm flutter test
fvm flutter build web --release
```

## Antigravity y arranque en español

Detén la sesión anterior en Antigravity. En Archivo → Abrir carpeta, abre
`~/Developer/.worktrees/StockFlow/codex-inventory-continuity`. Desde una terminal nueva en esa carpeta ejecuta

```sh
pwd
git branch --show-current
git rev-parse HEAD
fvm flutter --version
fvm flutter pub get
fvm flutter run -d chrome -t lib/main.dart
```

Confirma la rama codex/inventory-continuity y Flutter 3.50.0. Usa la ventana nueva de Chrome. El reinicio en caliente de una sesión abierta desde otro directorio conserva el proyecto anterior.

La aplicación registra los delegados de material_ui y cupertino_ui además de los generados. El aviso de synthetic-package es independiente de la resolución de MaterialLocalizations. Para probar el compilado web en una ventana privada abre http://127.0.0.1:8743/ después de ejecutar

```sh
fvm flutter build web --release -t lib/main.dart
python3 -m http.server 8743 --bind 127.0.0.1 --directory build/web
```
